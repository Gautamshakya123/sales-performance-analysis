# How the dashboard is built

## Quick way: open the ready-made project

The finished dashboard is `sales_performance.pbip` in this folder (a Power BI Project: the model and report
are saved as text files, so Git can show every change).

1. Open `sales_performance.pbip` in Power BI Desktop.
2. If the project is not at `D:\sales-performance-dashboard`, go to **Transform data > Edit parameters** and set
   `DataFolder` to your `data\processed` folder, then **Refresh**.
3. Check it: `powershell -ExecutionPolicy Bypass -File powerbi/test_model.ps1` (add `-Refresh` to reload the
   CSVs first). It checks 26 numbers against `docs/expected_kpi_values.md` and ends with "All checks passed".
4. Want a single file to share? **File > Save as**, pick **Power BI file (*.pbix)**.

The steps below explain how the same dashboard is built by hand, for learning or rebuilding.

# Building it by hand

Everything Power BI needs is ready in `data/processed/`. Follow these steps in Power BI Desktop and save
the file here as `powerbi/sales_performance.pbix`.

## 1. Load the data

1. **Home > Get data > Text/CSV**, and load each file from `data/processed/`:
   `FactSales`, `DimDate`, `DimCustomer`, `DimProduct`, `DimGeography`, `FactSalesTarget`.
   Choose **Transform Data** (not Load) the first time.
2. In Power Query, check each column type against [docs/data_dictionary.md](../docs/data_dictionary.md):
   - Dates: `Date` type. Money and Discount: `Decimal Number`. Counts and keys: `Whole Number`.
   - **`Postal Code`, `Customer ID`, `Order ID`, `Product ID`: Text** (Power BI may guess number for Postal Code and drop leading zeros).
3. Close & Apply. Row counts should be 9,994 / 1,826 / 793 / 1,894 / 632 / 108.

Cleaning is already done in the notebook `sales_performance_analysis.ipynb`, so no other Power Query steps are needed.
To keep the source-to-report flow reproducible, use **File > Options > Data source settings** to point at
the folder rather than hard-coding a path, and re-run the notebook before refreshing.

## 2. Model

1. **Model view**: create the relationships listed in [docs/data_model.md](../docs/data_model.md)
   (single direction; the Ship Date one inactive). Delete any relationship Power BI auto-detected that is not in that list.
2. Select DimDate > **Mark as date table** > `Date`.
3. Sort columns: `Month Name` by `Month Number`, `Weekday` by `Weekday Number`.
4. Hide from report view: `Product Key`, `Geography Key`, `Row ID`, the FactSales `Customer ID`,
   `Is Duplicate Line`, and the whole `FactSalesTarget` table except through measures.
5. Set `DimGeography[State]` data category to **State or Province**, `City` to **City**.

## 3. Measures

1. **Home > Enter data**, name the table `_Measures`, load it.
2. Add each measure from [measures.dax](measures.dax) (New measure, paste one at a time).
3. Formats: money `$#,0`, AOV `$#,0.00`, all `%` measures as Percentage with 1 decimal.
4. Delete the empty column from `_Measures` so it shows as a measure table.

## 4. Pages

| Page | Visuals |
|---|---|
| **Executive Overview** | Cards: Total Sales, Total Profit, Profit Margin %, Total Orders, Average Order Value. Line chart: Total Sales and Total Profit by DimDate Year Month. Bar: Sales and Profit by Region. Card or text box: `Executive Summary`. Slicers: Year, Region, Category |
| **Product Performance** | Bar: Profit by Sub-Category (sorted, red for negative). Table: Product Name, Sales, Profit, Margin with conditional formatting (red when Profit < 0); Top N filter for top/bottom 10. Scatter: Average Discount % vs Profit Margin % by Sub-Category. Matrix: Category x Year with Target Attainment % |
| **Customer Insights** | Bar: Total Customers by RFM Segment. Bar: Total Sales by RFM Segment. Table: Customer Name, RFM Segment, Frequency, Monetary, Recency Days. Card: New Customers, Repeat Customer %. Drill-through page "Customer Detail" on Customer Name |
| **Regional Performance** | Filled map or bar by State (Profit, colour by Profit Margin %). Matrix: Region > State with Sales, Profit, Margin, Average Discount % |

Then:
- **View > Sync slicers**: sync Year and Region across all four pages.
- Add a **report tooltip** page (Sales, Profit, Margin, Average Discount %) and set it on the main bar charts.
- Give every visual a title that states the question it answers (e.g. "Which sub-categories lose money?").
- Check contrast (dark text on light background) and use the same number formats everywhere.

## 5. Validate

Put the measures in table visuals and compare with [docs/expected_kpi_values.md](../docs/expected_kpi_values.md):
totals, each year, YoY %, YTD at 31 Mar / 30 Jun / 31 Dec 2017, each region and category. They must match.
Also check: slicers on every page, a year boundary (Dec 2016 vs Jan 2017), and that Total Orders by Region adds up to 5,009.

## 6. Finish

1. Save as `powerbi/sales_performance.pbix`.
2. Take one screenshot per page into `screenshots/` (`01_executive_overview.png` ... `04_regional_performance.png`)
   and the Model view as `05_data_model.png`.
3. Ask a friend to do three tasks (e.g. "find the most loss-making state", "which segment has the most at-risk
   sales", "what was 2017 growth?") and note where they got stuck.
