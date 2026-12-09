"""Corrected read/validation helpers. Importing this module performs no cloud action or write.

Framework v2: catalog-resolved locations retain exact storage case. Native canonical
multiset validation supports nested arrays/structs without set operations on complex columns.
"""
from urllib.parse import urlparse, unquote

FRAMEWORK_VERSION = "silver-common-v2-registered-locations"

def registered_delta_location(spark, table_reference, workspace_id, lakehouse_id, allowed_table_names):
    """Read official Delta catalog metadata, verify resource identity, return EXACT location."""
    from delta.tables import DeltaTable
    detail = DeltaTable.forName(spark, table_reference).detail().select("format", "location", "id").first()
    if str(detail["format"]).lower() != "delta":
        raise RuntimeError("Registered object is not a Delta table")
    location = detail["location"]
    parsed = urlparse(location)
    parts = [unquote(part) for part in parsed.path.split("/") if part]
    if (parsed.scheme != "abfss" or parsed.hostname != "onelake.dfs.fabric.microsoft.com"
            or str(parsed.username).casefold() != workspace_id.casefold()
            or len(parts) != 4 or parts[0].casefold() != lakehouse_id.casefold()
            or parts[1] != "Tables" or parts[2] != "dbo"
            or parts[3].casefold() not in {name.casefold() for name in allowed_table_names}
            or parsed.query or parsed.fragment):
        raise PermissionError("Registered Delta location is outside the reviewed resource/table allowlist")
    return {"location": location, "delta_table_id": str(detail["id"]), "physical_table_name": parts[3]}

def read_pinned_delta(spark, location, version):
    if type(version) is not int or version < 0:
        raise ValueError("Explicit nonnegative Delta version required")
    return spark.read.format("delta").option("versionAsOf", version).load(location)

def schema_signature(schema):
    return [(field.name, field.dataType.simpleString()) for field in schema.fields]

def compare_record_multisets(expected, actual):
    """Exact typed canonical JSON/count comparison. No payloads collected or written.

    Supports this project's strings/ints/decimals/dates/timestamps/arrays/structs.
    Map fields require an approved deterministic key-order canonicalization before use.
    """
    from pyspark.sql import functions as F
    if schema_signature(expected.schema) != schema_signature(actual.schema):
        raise AssertionError("Candidate/persisted schema signatures differ")
    options = {"ignoreNullFields": "false", "timeZone": "UTC",
               "timestampFormat": "yyyy-MM-dd'T'HH:mm:ss.SSSSSSXXX"}
    def counts(df, alias):
        return (df.select(F.to_json(F.struct(*[F.col(name) for name in df.columns]), options).alias("_canonical"))
                .groupBy("_canonical").agg(F.count(F.lit(1)).alias(alias)))
    joined = counts(expected, "_expected").join(counts(actual, "_actual"), "_canonical", "full_outer")
    en = F.coalesce(F.col("_expected"), F.lit(0))
    an = F.coalesce(F.col("_actual"), F.lit(0))
    row = joined.agg(F.sum(F.greatest(en-an, F.lit(0))).alias("missing"),
                     F.sum(F.greatest(an-en, F.lit(0))).alias("extra")).first()
    missing, extra = int(row["missing"] or 0), int(row["extra"] or 0)
    return {"missing_records": missing, "extra_records": extra, "equal": missing == 0 and extra == 0}
