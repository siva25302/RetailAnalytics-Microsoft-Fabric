# GitHub readiness report

Prepared December 10, 2026. Proposed repository name **RetailAnalytics-Microsoft-Fabric**.

## Publication status

**Prepared for owner review and explicit approval.** The local Git repository is initialized on main with no staged files, commits, or remote. Nothing was pushed or published. Preparation used local project artifacts and made no changes to Fabric, Power BI, Dataverse, Power Apps or Power Automate.

## Files prepared

| Location | Files | Contents |
| --- | ---: | --- |
| Repository root | 4 | README, case study, readiness report and Git ignore rules |
| Data | 9 | Seven synthetic CSVs, fixture documentation and local Python/SQLite validator |
| Docs | 7 | Architecture, business findings, validation evidence, integration and reproduction guides, and three-minute interview script |
| Engineering | 22 | Bronze SQL, Silver Python and six notebooks, Gold SQL and schema metadata |
| Report | 164 | Sanitized PBIP/PBIR, semantic template, JSON themes, six screenshots and a six-page PDF |
| Semantic | 4 | DAX definitions and query examples, plus Warehouse validation SQL |
| **Total** | **210** | Working tree, excluding local Git metadata |

Working-tree size including this report is **3,423,137 bytes (3.26 MiB)**. The largest file is the rendered report PDF at **322,383 bytes**.

## Security and privacy review

- Used an explicit source allowlist. Scanned every included text artifact for deployment GUIDs, personal email addresses, private URLs and hostnames, path and gateway indicators, connection string and credential assignments, tokens, secret signatures, private keys and long opaque payloads. No unresolved matches were found. Remaining network references are public JSON schema URLs and parameterized OneLake access expressions.
- Reviewed notebook code separately from notebook metadata. Removed attached workspace and Lakehouse metadata, cell outputs and execution counts. Replaced source deployment identifiers with explicit placeholders. Preserved only schema names, types and relevant data logic in the extracted Gold schema manifest.
- Removed the deployed PBIR connection string and service packaging metadata. The report points to a relative model template. Its model source uses placeholder identifiers. Workbook caches, access artifacts, model lineage tags and live configuration were omitted.
- Visually reviewed all six actual report captures and scanned all six PDF text layers. The captures show synthetic labels and aggregate values. Stripped PNG metadata and removed PDF document metadata. Verified identical pixel output for all screenshots and identical rendered pixels and extracted text for all PDF pages. Checked for embedded files, active content, links, annotations and form widgets.
- Exercised Git ignore behavior for secrets, raw CSVs, private binaries and local caches. All intended deliverables are visible to Git.
- One initial schema validation imported the source’s vendored library and generated 25 Python bytecode cache files. Those generated files were removed and validation was rerun with separate tooling. Existing source content was not edited. Cache directory timestamps may reflect the cleanup.

## Exclusions

| Omitted | Reason |
| --- | --- |
| Full source CSVs, Parquet/Delta copies and row-level query extracts | Keep public data small and avoid releasing raw customer attributes or private storage metadata |
| Credential files, authentication caches, gateway definitions, Power Platform app/flow bindings and operational exports | Remove identities, recipients, endpoint metadata and access configuration |
| Raw discovery, SQL/DAX responses, audit and job logs, request payloads, approval records, and backup versions | Publish validated aggregate evidence without operational identifiers |
| PBIX files, private report links, service packaging files, vendored libraries and Microsoft built-in theme file | Keep public source reviewable and exclude embedded state or third-party payloads |
| Resume, job-application spreadsheet, unrelated interview and external-project notes, third-party SQL PDFs, practice deployments and superseded two-page report exports | Portfolio scope and privacy |

The inventory covered all 15 top-level source folders, including the empty SQL staging folder, the earlier Power BI report, and the practice work. Completion evidence was traced from Bronze and Silver through Gold, semantic deployment/recovery, DateTime compatibility, KPI release and both report implementations. The six-page release supplies the published media and report counts.

## Verification

- Recounted the four principal source CSVs and the persisted KPI, extended, foundation and report check statuses. Cross-checked the report release counts with the PBIR layout inventory.
- Parsed the packaged JSON, PBIP/PBIR, semantic metadata and notebook code. Validated 155 schema-bearing definitions and themes against Microsoft schemas. Verified the relative report and model pointers, resource path, 134 visual objects, 178 explicit field expressions, six pages, six reset bookmarks, 36 page-navigation buttons, one Back action and page interaction targets.
- Checked all relative Markdown paths and anchors. Verified SQL/DAX references and seven CSV headers. The fixture passed independent Python and SQLite aggregations.
- Confirmed the local repository has no commit history or remote and contains no unexpectedly large files.

## Remaining limitations

- The public PBIP/PBIR and model are templates. They need environment-specific binding and Desktop or service runtime acceptance. Reproduction requires constructing the omitted deployment orchestration and supplying your own Fabric resources.
- Report browser click and hover behavior, performance profiles, accessibility and restricted-reader authorization remain unverified.
- Power Apps requires binding and context verification. Power Automate was reviewed read-only and awaits an approved controlled notification test.
- Findings come from a historical synthetic build. The small fixture does not reproduce the full release totals. Currency basis, target calibration, historical attribution, Product precision and causal promotion analysis remain limited as documented in the [technical notes](docs/Technical_Architecture.md) and [business findings](docs/Business_Findings.md).
