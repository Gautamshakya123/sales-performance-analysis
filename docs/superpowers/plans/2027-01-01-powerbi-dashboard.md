# Power BI Dashboard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a working `powerbi/sales_performance.pbix` (4 pages) built from `data/processed/`, with measures proven equal to `docs/expected_kpi_values.md`, plus 5 screenshots.

**Architecture:** The dashboard is written as a Power BI Project (PBIP): a TMDL semantic model and a PBIR report
definition, both plain text in `powerbi/`. Power BI Desktop opens the `.pbip`, refreshes from the CSVs and saves the `.pbix`.
A PowerShell test queries the running model through the ADOMD client that ships with Power BI Desktop.

**Tech Stack:** Power BI Desktop 2.161 (PBIP, TMDL, PBIR), Power Query M, DAX, PowerShell 5.1.

**Spec:** `docs/superpowers/specs/2027-01-01-powerbi-dashboard-design.md`

## Global Constraints

- Data comes only from the 6 CSVs in `data/processed/`; no numbers typed in by hand.
- Relationships exactly as `docs/data_model.md`: single direction, Ship Date inactive, no bi-directional filters.
- Measures exactly as `powerbi/measures.dax` (names unchanged; the README and docs refer to them).
- Measure results must match `docs/expected_kpi_values.md` to the cent (percentages to 0.01).
- Power BI Desktop installed on D:; all downloads on D:, asked first.
- Push to GitHub only after the user says yes.

## Review Focus

- `Postal Code` loaded as text: a number type would drop leading zeros (05408 -> 5408). Test: row with Postal Code `05408` exists.
- Year boundary: orders dated 2016-12-31 and 2017-01-01 fall in the right year. Test: yearly totals equal expected values.
- `Total Orders` by Region adds up to 5,009 (no double counting across the relationship). Test in Task 2.
- `Sales YoY %` for 2014 is blank, not an error or infinity. Test in Task 2.
- The `DataFolder` parameter points at the repo's `data/processed`; a clone elsewhere must only change that one value. Stated in `BUILD_GUIDE.md`.

---

### Task 1: Install Power BI Desktop on D:

**Files:** none in the repo.

- [ ] **Step 1:** Installer `D:\PowerBI-setup\PBIDesktopSetup_x64.exe` downloaded; Authenticode status `Valid`, signer Microsoft Corporation.
- [ ] **Step 2:** Launch the installer. The user accepts the license, sets the folder to `D:\Program Files\Microsoft Power BI Desktop\` and approves the admin prompt.
- [ ] **Step 3:** Verify: `Test-Path "D:\Program Files\Microsoft Power BI Desktop\bin\PBIDesktop.exe"` returns `True`.

### Task 2: Semantic model (TMDL) + model test

**Files:**
- Create: `powerbi/sales_performance.pbip`
- Create: `powerbi/sales_performance.SemanticModel/definition.pbism` and `definition/` (`database.tmdl`, `model.tmdl`, `expressions.tmdl`, `relationships.tmdl`, `tables/<Table>.tmdl` for FactSales, DimDate, DimCustomer, DimProduct, DimGeography, FactSalesTarget, _Measures)
- Create: `powerbi/test_model.ps1`

**Interfaces:**
- Produces: table and column names identical to the CSV headers; measure names identical to `measures.dax`; parameter `DataFolder` (text).
- `test_model.ps1` finds the running model's port in `%LOCALAPPDATA%\Microsoft\Power BI Desktop\AnalysisServicesWorkspaces\*\Data\msmdsrv.port.txt`, loads `Microsoft.AnalysisServices.AdomdClient.dll` from the Desktop `bin` folder, runs DAX queries, and exits 1 on any mismatch.

- [ ] **Step 1: Write the failing test** `powerbi/test_model.ps1` with these checks (expected values copied from `docs/expected_kpi_values.md`):
  - `[Total Sales]` = 2297200.86, `[Total Profit]` = 286397.02, `[Total Orders]` = 5009, `[Total Quantity]` = 37873
  - by `DimDate[Year]`: 2014 Sales 484247.50, 2015 470532.51, 2016 609205.60, 2017 733215.26; 2017 Orders 1687
  - `[Sales YoY %]` 2015 = -0.0283, 2016 = 0.2947, 2017 = 0.2036 (±0.0001); 2014 is blank
  - `[Sales YTD]` at 2017-06-30 = 256909.23
  - sum of `[Total Orders]` over `DimGeography[Region]` = 5009; Central Sales = 501239.89
  - `COUNTROWS(FILTER(DimGeography, DimGeography[Postal Code] = "05408"))` >= 1
  - row counts: FactSales 9994, DimDate 1826, DimCustomer 793, DimProduct 1894, DimGeography 632, FactSalesTarget 108
  - `[Target Attainment %]` for 2017 Furniture ≈ 0.984 (±0.001)
- [ ] **Step 2:** Run with no model open → exits 1 ("no running Power BI model").
- [ ] **Step 3:** Write the TMDL model: CSV sources via `Csv.Document(File.Contents(DataFolder & "\\X.csv"), [Delimiter=",", Encoding=65001])` + promoted headers + explicit types (dates, decimals, whole numbers; IDs and Postal Code text); relationships per `docs/data_model.md`; `DimDate` marked as date table (`dataCategory: Time`, `Date` key); `Month Name` sorted by `Month Number`, `Weekday` by `Weekday Number`; keys and `Is Duplicate Line` hidden; measures from `measures.dax` in `_Measures` with format strings (money `\$#,0`, AOV `\$#,0.00`, % `0.0%`).
- [ ] **Step 4:** Open `sales_performance.pbip` in Desktop, refresh, run `powershell -File powerbi/test_model.ps1` → all checks PASS, exit 0.
- [ ] **Step 5: Commit** `powerbi/sales_performance.pbip powerbi/sales_performance.SemanticModel powerbi/test_model.ps1`.

### Task 3: Report pages (PBIR)

**Files:**
- Create: `powerbi/sales_performance.Report/definition.pbir` and `definition/` (report, pages, visuals)

**Interfaces:**
- Consumes: measure and column names from Task 2.

Pages and visuals (from `BUILD_GUIDE.md` §4):
1. **Executive Overview:** 5 cards (Total Sales, Total Profit, Profit Margin %, Total Orders, Average Order Value); line chart Sales + Profit by `DimDate[Year Month]`; clustered bar Sales and Profit by Region; card `Executive Summary`; slicers Year, Region, Category.
2. **Product Performance:** bar Profit by Sub-Category; table Product Name / Sales / Profit / Profit Margin %; scatter Average Discount % vs Profit Margin % by Sub-Category; matrix Category × Year with Target Attainment %.
3. **Customer Insights:** bar Total Customers by RFM Segment; bar Total Sales by RFM Segment; table Customer Name, RFM Segment, Frequency, Monetary, Recency Days; cards New Customers, Repeat Customer %.
4. **Regional Performance:** bar Profit by State; matrix Region > State with Sales, Profit, Profit Margin %, Average Discount %.
Every visual has a question-style title. Year and Region slicers on every page.

- [ ] **Step 1:** Write the report definition.
- [ ] **Step 2:** Reopen in Desktop → no "can't load" errors; every visual renders with data (screenshot check of each page).
- [ ] **Step 3:** Rerun `test_model.ps1` → PASS (report changes must not touch the model).
- [ ] **Step 4: Commit** `powerbi/sales_performance.Report`.

### Task 4: Save .pbix, screenshots, docs, push

**Files:**
- Create: `powerbi/sales_performance.pbix`, `screenshots/01_executive_overview.png` … `04_regional_performance.png`, `05_data_model.png`
- Modify: `README.md` (Screenshots section, roadmap ticks, structure), `powerbi/BUILD_GUIDE.md` (how to open the PBIP / set DataFolder), `screenshots/README.md`, `.gitignore` (`powerbi/**/.pbi/localSettings.json`, `powerbi/**/.pbi/cache.abf`)

- [ ] **Step 1:** In Desktop: File > Save as `powerbi/sales_performance.pbix`.
- [ ] **Step 2:** Capture each page and the model view to PNG (window capture via PowerShell `CopyFromScreen`).
- [ ] **Step 3:** Update the docs; check README image links resolve (`Test-Path` each).
- [ ] **Step 4: Commit**, then ask the user; on yes, `git push`.
