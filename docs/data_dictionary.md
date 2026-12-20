# Data dictionary

## Source

| Item | Value |
|---|---|
| Dataset | Sample - Superstore (Tableau sample data, US office-supplies retailer) |
| File | `data/raw/Sample - Superstore.csv` (2,287,806 bytes, Windows-1252 encoding) |
| Downloaded from | https://huggingface.co/datasets/Vidulaae/sales-analysis (public mirror) |
| Original publisher | Tableau (ships with Tableau Desktop as "Sample - Superstore"); also on Kaggle |
| Download date | 2026-12-20 |
| License / usage | Sample data published by Tableau for learning and demos. Fine for a learning portfolio; not for commercial use. Cite the source |
| Size | 9,994 rows x 21 columns; orders from 2014-01-03 to 2017-12-30 |

The raw file is never edited. All changes are made in the notebook `sales_performance_analysis.ipynb` and listed in
[data_quality_report.md](data_quality_report.md).

## Processed tables (`data/processed/`, UTF-8 CSV)

### FactSales: one row per order line (9,994 rows)

| Column | Type | Description |
|---|---|---|
| Row ID | Whole number | Source line number, unique |
| Order ID | Text | Order identifier; repeats for each product in the order |
| Order Date | Date | Date ordered. Active relationship to DimDate |
| Ship Date | Date | Date shipped. Inactive relationship to DimDate |
| Ship Mode | Text | Standard Class, Second Class, First Class, Same Day |
| Ship Days | Whole number | Ship Date - Order Date |
| Customer ID | Text | Key to DimCustomer |
| Product Key | Whole number | Surrogate key to DimProduct (hide in report) |
| Geography Key | Whole number | Surrogate key to DimGeography (hide in report) |
| Sales | Decimal | Revenue for the line, after discount (USD) |
| Quantity | Whole number | Units |
| Discount | Decimal | Discount rate 0-0.8 (0.2 = 20%) |
| Profit | Decimal | Profit for the line (USD); negative = loss |
| Is Duplicate Line | True/False | True for the 2 identical lines (Row ID 3406/3407), kept on purpose |

### DimDate: one row per day, 2014-01-01 to 2018-12-31 (1,826 rows)

Ends in 2018 because some December 2017 orders ship in January 2018.

| Column | Type | Description |
|---|---|---|
| Date | Date | Key. Mark as date table |
| Year | Whole number | 2014-2018 |
| Quarter | Text | Q1-Q4 |
| Month Number | Whole number | 1-12 (sort Month Name by this) |
| Month Name | Text | Jan-Dec |
| Year Month | Text | e.g. 2017-11 |
| ISO Week | Whole number | ISO week number |
| Weekday Number | Whole number | 1 = Monday (sort Weekday by this) |
| Weekday | Text | Mon-Sun |

### DimCustomer: one row per customer (793 rows)

| Column | Type | Description |
|---|---|---|
| Customer ID | Text | Key |
| Customer Name | Text | |
| Segment | Text | Consumer, Corporate, Home Office (customer type from the source) |
| First Order Date / Last Order Date | Date | First and last order in the data |
| Frequency | Whole number | Distinct orders, full history |
| Monetary | Decimal | Total sales, full history |
| Lifetime Profit | Decimal | Total profit, full history |
| Recency Days | Whole number | Days from last order to 2017-12-31 |
| R Score / F Score / M Score | Whole number | 1-5 |
| RFM Code | Text | e.g. "545" |
| RFM Segment | Text | See [rfm_methodology.md](rfm_methodology.md) |
| Average Order Value | Decimal | Monetary / Frequency |
| Acquired In Last Year | True/False | First order in 2017 |

### DimProduct: one row per product ID + name (1,894 rows)

| Column | Type | Description |
|---|---|---|
| Product Key | Whole number | Surrogate key. Needed because 32 Product IDs have two different names in the source |
| Product ID | Text | Source product code |
| Product Name | Text | |
| Category | Text | Furniture, Office Supplies, Technology |
| Sub-Category | Text | 17 values |

### DimGeography: one row per location (632 rows)

| Column | Type | Description |
|---|---|---|
| Geography Key | Whole number | Surrogate key |
| Country | Text | Always United States |
| Region | Text | Central, East, South, West |
| State | Text | 49 states (incl. District of Columbia) |
| City | Text | |
| Postal Code | Text | 5-digit ZIP, leading zeros restored. Not unique to one city |

### FactSalesTarget: one row per month x category (108 rows, 2015-2017)

| Column | Type | Description |
|---|---|---|
| Month Start | Date | First day of the month. Relationship to DimDate[Date] |
| Category | Text | Matched to DimProduct[Category] in DAX with TREATAS |
| Sales Target | Decimal | **Assumption:** same month last year sales x 1.10 |
