# Metric definitions

DAX for every measure: [`powerbi/measures.dax`](../powerbi/measures.dax).
Numbers each measure must show: [`expected_kpi_values.md`](expected_kpi_values.md).

| Metric | Definition | Formula | Format | All-data value |
|---|---|---|---|---|
| Total Sales | Revenue charged, after discount | SUM(Sales) | $#,0 | 2,297,200.86 |
| Total Profit | Profit as recorded (can be negative) | SUM(Profit) | $#,0 | 286,397.02 |
| Total Quantity | Units sold | SUM(Quantity) | #,0 | 37,873 |
| Total Orders | Distinct orders | DISTINCTCOUNT(Order ID) | #,0 | 5,009 |
| Total Customers | Distinct customers who bought | DISTINCTCOUNT(Customer ID) | #,0 | 793 |
| Profit Margin % | Profit per dollar of sales | Total Profit / Total Sales | 0.0% | 12.5% |
| Average Order Value | Sales per order | Total Sales / Total Orders | $#,0.00 | 458.61 |
| Average Discount % | Simple average of line discount (not sales-weighted) | AVERAGE(Discount) | 0.0% | 15.6% |
| Loss Lines | Order lines with negative profit | COUNTROWS where Profit < 0 | #,0 | 1,871 |
| Sales YTD | Sales from 1 Jan of the year to the latest date in context | TOTALYTD | $#,0 | see expected values |
| Sales Previous Year | Same period one year earlier | SAMEPERIODLASTYEAR | $#,0 | |
| Sales YoY % | Growth vs same period last year | (Sales - PY) / PY | +0.0% | 2017: +20.4% |
| Profit YoY % | Profit growth vs same period last year | (Profit - PY) / PY | +0.0% | 2017: +14.2% |
| Sales Target | **Assumed** target: same month last year x 1.10, per category | SUM(Sales Target) | $#,0 | 2015-2017 only |
| Target Attainment % | Sales / target, over months that have a target | Sales In Target Months / Sales Target | 0.0% | |
| Target Gap | Sales minus target, over months that have a target | | $#,0 | |
| New Customers | Customers whose first order in the data falls in the selected period | | #,0 | 2017: 11 |
| Repeat Customer % | Customers with 2+ orders in the period / all customers in the period | | 0.0% | |

All ratios use `DIVIDE`, so a zero or blank denominator returns blank instead of an error.

## RFM fields (columns on DimCustomer)

| Field | Definition |
|---|---|
| Recency Days | Days from last order to the analysis date (2017-12-31) |
| Frequency | Distinct orders over the full history |
| Monetary | Total sales over the full history |
| R / F / M Score | 1-5 from quintile cut-offs; see [rfm_methodology.md](rfm_methodology.md) |
| RFM Segment | Champions, Loyal, Potential Loyalists, New Customers, At Risk, Hibernating, Need Attention |
