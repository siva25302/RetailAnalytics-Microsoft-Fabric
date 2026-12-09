# Power BI report artifacts

- [Media](media) holds the six final service-rendered screenshots and the [rendered PDF](media/RetailAnalytics_BusinessIntelligence.pdf).
- [PBIR definition](RetailAnalytics_BusinessIntelligence.Report) preserves pages, visual configuration, bookmarks and field bindings. Its entry points are the [PBIP file](RetailAnalytics_BusinessIntelligence.pbip) and [PBIR link](RetailAnalytics_BusinessIntelligence.Report/definition.pbir).
- [Semantic-model template](RetailAnalytics_BusinessIntelligence.SemanticModel) represents the 77-measure baseline. The PBIR points to this relative model path. The model source has placeholders for your own Fabric items.
- [Original KPI theme](themes/RetailAnalytics_Theme.json) is available alongside the [final custom report theme](RetailAnalytics_BusinessIntelligence.Report/StaticResources/RegisteredResources/RetailAnalytics_Report_Theme.json).

The report keeps its built-in Power BI base-theme name. The vendor theme payload and service packaging metadata are excluded. If your Desktop build cannot resolve the built-in theme, select the corresponding installed base theme and import the included custom theme. The templates were checked locally. Desktop opening, live binding and publishing were outside the portfolio preparation.
