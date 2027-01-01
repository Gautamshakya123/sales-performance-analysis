<div align="center">

# 📊 Sales Performance Analysis

**Where does a growing retailer actually make, and lose, its money?**

An end-to-end sales analytics project on 9,994 retail orders: data cleaning, a star-schema data model,
RFM customer segmentation and SQL-validated KPIs. The analysis is in **one easy-to-read Jupyter notebook**,
and the results are in a **4-page Power BI dashboard** whose numbers are tested against the notebook.

![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-F37626?logo=jupyter&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-data%20cleaning-150458?logo=pandas&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-validation-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-4--page%20dashboard-F2C811?logo=powerbi&logoColor=black)

[Dashboard](#-dashboard) • [Key findings](#-key-findings) • [Recommendations](#-recommendations) • [How it works](#-how-it-works) •
[Run it](#-run-it-yourself) • [Notebook](sales_performance_analysis.ipynb) • [Full report](docs/findings.md)

</div>

---

## 🧭 At a glance

| Total sales | Total profit | Profit margin | Orders | Customers | Period |
|:---:|:---:|:---:|:---:|:---:|:---:|
| **$2.30M** | **$286K** | **12.5%** | **5,009** | **793** | 2014 to 2017 |

Sales grew **+20.4%** in 2017, but profit grew only **+14.2%** and the margin slipped from 13.4% to 12.7%.
The business is growing, but each extra dollar of sales earns less. This project finds out why.

## 📊 Dashboard

Four pages, each answering one business question. Every visual title is a question, and Year and Region
slicers filter every page.

**Executive Overview:** how much we sold and earned, the monthly trend, and which regions lead.
![Executive Overview](screenshots/01_executive_overview.png)

**Product Performance:** which sub-categories lose money, whether discounts kill margin, and target attainment.
![Product Performance](screenshots/02_product_performance.png)

**Customer Insights:** RFM customer groups, first-time and repeat customers.
![Customer Insights](screenshots/03_customer_insights.png)

**Regional Performance:** which states lose money, and how regions compare.
![Regional Performance](screenshots/04_regional_performance.png)

## 💡 Key findings

### 1. Discounts above 20% lose money at every level

<img src="images/margin_by_discount.png" width="600" alt="Profit margin by discount band: positive up to 20%, negative above">

The 1,393 order lines discounted above 20% lost **$135,376**. That equals **47% of the company's total profit**.

### 2. Furniture barely breaks even, and Tables lose money

<img src="images/profit_by_subcategory.png" width="520" alt="Profit by sub-category: Tables, Bookcases and Supplies are negative">

Furniture is 32% of sales but earns only a **2.5% margin**. **Tables lose $17,725**, while Copiers earn a 37% margin.

### 3. Four high-discount states lose $70.9K

Texas, Ohio, Pennsylvania and Illinois give average discounts of **32-39%** and lose money in every one of them.
The Central region has the highest discounts (24%) and the lowest margin (7.9%).

### 4. The biggest customer group by sales is "At Risk"

<img src="images/sales_by_rfm_segment.png" width="600" alt="Share of sales by RFM segment: At Risk is the largest">

RFM segmentation shows that **135 "At Risk" customers bring 20.6% of all sales** but have not ordered for about 7 months.
Only **11 new customers** joined in 2017, so growth depends on existing buyers.

### 5. Sales are strongly seasonal

<img src="images/monthly_sales_profit.png" width="700" alt="Monthly sales and profit 2014-2017 with peaks every September to December">

September to December brings **half of the year's sales**. November 2017 was the best month ($118K).

## ✅ Recommendations

| # | Action | Evidence |
|:---:|---|---|
| 1 | Require manager approval for discounts above 20% | Those lines lost $135K |
| 2 | Review discounting in Texas, Ohio, Pennsylvania and Illinois first | -$70.9K together |
| 3 | Re-price or stop discounting Tables and Bookcases | Tables alone lost $17.7K |
| 4 | Win back "At Risk" customers before the Q4 peak | 20.6% of sales, ~7 months inactive |
| 5 | Invest in new-customer acquisition | Only 11 new customers in 2017 |

> Discount and loss move together in this data. That does not prove the discount *causes* the loss; the
> full report covers this and other limitations: [docs/findings.md](docs/findings.md).

## ⚙️ How it works

```mermaid
flowchart LR
    A[Raw CSV<br/>9,994 rows] --> B[Quality check<br/>+ cleaning]
    B --> C[Star schema<br/>1 fact + 4 dims]
    C --> D[RFM segments<br/>+ sales targets]
    D --> E{Double-check<br/>pandas + SQL}
    E -->|totals match| F[6 CSVs for<br/>Power BI]
    E --> G[Analysis<br/>+ charts]
    G --> H[Findings &<br/>recommendations]
```

Everything happens in [`sales_performance_analysis.ipynb`](sales_performance_analysis.ipynb), in 10 short parts.
Each part starts with a plain-English note on what it does and why.

| Step | What it does |
|---|---|
| **Data quality** | Profiles nulls, duplicates, dates and odd values; fixes encoding, extra spaces and lost ZIP-code zeros. **No rows dropped**; every decision is documented |
| **Star schema** | `FactSales` (one row per order line) plus `DimDate`, `DimCustomer`, `DimProduct` and `DimGeography`, with surrogate keys where the source IDs are not unique |
| **RFM segmentation** | Scores each customer 1-5 on Recency, Frequency and Monetary value using quintiles, with tested boundaries, then sorts them into 7 segments such as Champions and At Risk |
| **Validation** | Totals are reconciled twice: once in pandas and once independently in **SQL (SQLite)** from the raw file. The notebook stops if anything doesn't match |
| **Power BI dashboard** | A Power BI Project (`.pbip`) with the star schema, 23 DAX measures (YoY, YTD, target attainment, new and repeat customers) and 4 report pages. A test script checks 26 numbers in the live model against the notebook |

### Data model

```mermaid
erDiagram
    DimDate ||--o{ FactSales : "Order Date"
    DimCustomer ||--o{ FactSales : "Customer ID"
    DimProduct ||--o{ FactSales : "Product Key"
    DimGeography ||--o{ FactSales : "Geography Key"
    DimDate ||--o{ FactSalesTarget : "Month Start"
```

## 🚀 Run it yourself

```bash
git clone https://github.com/Gautamshakya123/sales-performance-analysis.git
cd sales-performance-analysis
pip install -r requirements.txt
jupyter notebook sales_performance_analysis.ipynb
```

Then choose **Kernel > Restart & Run All**. It runs in about 10 seconds. The saved notebook already shows
every output, so you can also just read it on GitHub.

**Open the dashboard** (Windows, free [Power BI Desktop](https://www.microsoft.com/download/details.aspx?id=58494)):

1. Open `powerbi/sales_performance.pbip` in Power BI Desktop.
2. If you cloned to a different folder, go to **Transform data > Edit parameters** and set `DataFolder`
   to your `data\processed` folder.
3. Click **Refresh**. Optional check: `powershell -ExecutionPolicy Bypass -File powerbi/test_model.ps1`
   should end with "All checks passed".

## 📁 Project structure

```text
├── sales_performance_analysis.ipynb   ⭐ the whole project, step by step
├── data/
│   ├── raw/                Sample - Superstore.csv (never modified)
│   └── processed/          star-schema CSVs for Power BI
├── docs/
│   ├── findings.md         findings, recommendations, limitations
│   ├── requirements.md     business questions, audience, KPI decisions
│   ├── data_dictionary.md  every table and column, source and license
│   ├── metric_definitions.md  KPI formulas
│   ├── data_model.md       star schema and relationships
│   ├── rfm_methodology.md  RFM cut-offs, rules and boundary tests
│   ├── data_quality_report.md  profile, cleaning decisions, reconciliation
│   ├── expected_kpi_values.md  numbers the Power BI measures must match
│   └── analysis_tables.md  all evidence tables
├── powerbi/
│   ├── sales_performance.pbip   ⭐ open this in Power BI Desktop
│   ├── sales_performance.SemanticModel/  tables, relationships, measures (TMDL text)
│   ├── sales_performance.Report/         the 4 report pages (PBIR text)
│   ├── test_model.ps1      checks the live model's numbers against the notebook
│   ├── measures.dax        all DAX measures, readable in one file
│   └── BUILD_GUIDE.md      how the dashboard is built, step by step
├── images/                 charts used in this README
└── screenshots/            one PNG per dashboard page
```

## 🗺️ Roadmap

- [x] Data cleaning, star schema, RFM segmentation
- [x] Pandas + SQL validation of every total
- [x] Findings and recommendations
- [x] DAX measures and Power BI build guide
- [x] Power BI dashboard (4 pages: Executive, Product, Customer, Regional)
- [x] Dashboard screenshots
- [ ] Publish to Power BI Service (needs a work or school account)

## 📚 Dataset

**Sample - Superstore**: a US office-supplies retailer, 9,994 order lines, 21 columns, January 2014 to December 2017.
Published by Tableau as free sample data for learning; the copy here comes from a
[public Hugging Face mirror](https://huggingface.co/datasets/Vidulaae/sales-analysis). It is included for learning
and portfolio use only. Details are in [docs/data_dictionary.md](docs/data_dictionary.md).

## 📄 License

Code and documentation: [MIT](LICENSE). The dataset is Tableau sample data and is not covered by the MIT license.

## 👤 Author

**Gautam Shakya** · [GitHub @Gautamshakya123](https://github.com/Gautamshakya123)

If you found this useful, a ⭐ is appreciated!
