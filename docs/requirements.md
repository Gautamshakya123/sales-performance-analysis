# Business requirements

## Problem

Sales leaders can see that revenue is growing but not *where* profit is made or lost, which customers
are slipping away, or whether the business is on target. The dashboard must answer business questions,
not just show charts.

## Audience and decisions supported

| Audience | Main question | Decision supported |
|---|---|---|
| Executive | Are sales and profit growing, and are we on target? | Where to focus next quarter |
| Sales manager | Which products and discounts make or lose money? | Pricing and discount review, inventory focus |
| Regional manager | Which regions and states underperform? | Regional intervention |
| Sales / marketing | Which customers are valuable, new or at risk? | Customer retention and win-back |

## Business questions

1. How are revenue, orders, quantity, profit and average order value changing over time?
2. Which products, categories, regions and ship modes drive or reduce profit?
3. Which customers are high-value, at risk of becoming inactive, or newly acquired?
4. Are targets being achieved? Where are the largest gaps?
5. What should sales managers do first?

## Scope

| Item | Decision |
|---|---|
| Data | Sample Superstore (US office-supplies retailer), 9,994 order lines, Jan 2014 to Dec 2017 |
| Refresh | Weekly assumed. The public dataset is static, so "refresh" means re-running the notebook and refreshing Power BI |
| Filters | Date (year, quarter, month), Region, State, Customer Segment, RFM Segment, Category, Sub-Category, Ship Mode |
| Channel | **Not available** in the source. Ship Mode is offered as a filter instead; it is not a sales channel |
| Currency | US dollars, as recorded. No currency conversion |
| Pages | Executive Overview, Product Performance, Customer Insights, Regional Performance |

## KPI definitions (agreed)

Full definitions with formulas are in [metric_definitions.md](metric_definitions.md). Key decisions:

- **Order** = distinct `Order ID`. One order has several lines (one per product); never count rows as orders.
- **Revenue (Sales)** = the `Sales` column as recorded. The source has no list price, so Sales is treated as
  the amount charged **after** discount (the usual reading of this dataset). Discount is reported separately.
- **Profit** = the `Profit` column as recorded. Negative profit is real (loss-making sale), not an error.
- **Date** = Order Date, unless a visual says "by ship date".
- **Target** = same month of the previous year +10%, per category. **This is an assumption**: the
  source has no targets. 2014 has no target (no prior year). Targets are only meaningful at Category level or above.

## Known limitations

- Sample data; it does not represent a real company's full sales process (no returns table, costs, channels or real targets).
- Customer data starts in 2014, so every customer's "first order" in 2014 is the first one *in the data*,
  not necessarily their first ever. New-customer counts for 2014 are overstated.
- RFM is calculated on the full history and does not change with the date slicer.
- Postal code to city is not one-to-one; maps should use State, not postal code.
