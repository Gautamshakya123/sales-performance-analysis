# Data model

Star schema: one fact table at order-line grain, four dimensions, plus a small target fact at
month x category grain. All relationships are one-to-many, single direction (dimension filters fact).

```mermaid
erDiagram
    DimDate ||--o{ FactSales : "Date = Order Date (active)"
    DimDate ||--o{ FactSales : "Date = Ship Date (inactive)"
    DimCustomer ||--o{ FactSales : "Customer ID"
    DimProduct ||--o{ FactSales : "Product Key"
    DimGeography ||--o{ FactSales : "Geography Key"
    DimDate ||--o{ FactSalesTarget : "Date = Month Start"

    FactSales {
        int RowID
        string OrderID
        date OrderDate
        date ShipDate
        string ShipMode
        string CustomerID FK
        int ProductKey FK
        int GeographyKey FK
        decimal Sales
        int Quantity
        decimal Discount
        decimal Profit
    }
    DimDate {
        date Date PK
        int Year
        string Quarter
        int MonthNumber
        string MonthName
    }
    DimCustomer {
        string CustomerID PK
        string CustomerName
        string Segment
        string RFMSegment
        int RScore
        int FScore
        int MScore
    }
    DimProduct {
        int ProductKey PK
        string ProductID
        string ProductName
        string Category
        string SubCategory
    }
    DimGeography {
        int GeographyKey PK
        string Region
        string State
        string City
        string PostalCode
    }
    FactSalesTarget {
        date MonthStart FK
        string Category
        decimal SalesTarget
    }
```

## Relationship list (to set in Power BI)

| From (one) | To (many) | Cardinality | Filter direction | Active |
|---|---|---|---|---|
| DimDate[Date] | FactSales[Order Date] | 1:* | Single | Yes |
| DimDate[Date] | FactSales[Ship Date] | 1:* | Single | **No** (use `USERELATIONSHIP`) |
| DimCustomer[Customer ID] | FactSales[Customer ID] | 1:* | Single | Yes |
| DimProduct[Product Key] | FactSales[Product Key] | 1:* | Single | Yes |
| DimGeography[Geography Key] | FactSales[Geography Key] | 1:* | Single | Yes |
| DimDate[Date] | FactSalesTarget[Month Start] | 1:* | Single | Yes |

FactSalesTarget has no relationship to DimProduct: category is matched in the `Sales Target` measure with
`TREATAS`, which avoids a many-to-many relationship.

## Why these choices

- **Surrogate keys for product and geography**: 32 Product IDs carry two names, and one postal code covers
  two cities. Keying on the raw ID would create duplicate keys on the "one" side and break the relationship.
- **RFM columns live on DimCustomer**: an RFM segment slicer then filters sales through the normal relationship,
  with no bi-directional filtering.
- **No bi-directional relationships**: none was needed.
