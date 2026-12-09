# Data engineering artifacts

- [Bronze](bronze) contains read-only source profiling and reconciliation query patterns.
- [Silver](silver) includes reusable PySpark source and six dry-run notebooks. The notebook code includes the shared runtime it uses. Standalone Python modules are implementation references with project-specific shared globals.
- [Gold](gold) contains Warehouse table and control DDL, SCD Type 1/2 operations, expected mappings, dimension and fact loads, synthetic SQL test patterns and reconciliation checks.

The original Silver publication controller and Gold execution wrappers depended on private discovery, pinned runtime evidence and guarded approvals. The public SQL represents ordered batches with shared variables, temp tables and transaction scope. Follow the [reproduction guide](../docs/Reproduction.md) for the order and dependencies.
