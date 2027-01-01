# Power BI dashboard: short design

**Intent:** finish the portfolio project by adding the real Power BI dashboard (`powerbi/sales_performance.pbix`)
and its screenshots, so the GitHub repo shows Power BI skills as well as the Python analysis.

**Goals**
- A working `.pbix` built on the 6 CSVs in `data/processed/`, with the star-schema relationships from
  `docs/data_model.md` and all measures from `powerbi/measures.dax`.
- 4 report pages as in `powerbi/BUILD_GUIDE.md`: Executive Overview, Product Performance, Customer Insights,
  Regional Performance.
- Every measure checked against `docs/expected_kpi_values.md`.
- 5 screenshots (4 pages + model view) in `screenshots/`, README roadmap ticked, pushed to GitHub (ask before pushing).

**Non-goals:** publishing to the Power BI Service, scheduled refresh, custom visuals, changing the data pipeline.

**Anti-goals:** numbers in the dashboard that disagree with the notebook; decorative visuals that answer no question.

**Constraints:** Power BI Desktop is Windows-only and was not installed; the user chose to install it on D:.
Downloads go on D: and need the user's OK first.

## Approaches

| Approach | Trade-off | Picked? |
|---|---|---|
| Build everything by clicking in Power BI Desktop (computer use) | Works, but slow and fragile; hard to redo | No |
| **Write a Power BI Project (PBIP: TMDL model + report definition as text), open it in Desktop, save as .pbix** | Fast, repeatable, reviewable in git; visual layout may need small fixes in Desktop | **Yes** (user approved) |
| HTML dashboard instead of Power BI | No install, but not Power BI, which is the point of the project | No |

## Decided
- Install Power BI Desktop (official Microsoft installer) on D:.
- Data is loaded from CSV with a `DataFolder` parameter so the project is not tied to one path.
- Keep the PBIP source in `powerbi/` next to the `.pbix`.

## Left to the builder
Visual types and layout details per page, colours, and exact formatting, following the build guide.
