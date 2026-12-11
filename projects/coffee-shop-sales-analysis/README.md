# Coffee Shop Sales Analysis

**Industry:** Retail / Food and Beverage  
**Tools:** Power BI, Power Query, DAX, PowerPoint  
**Skills:** Exploratory data analysis, KPI design, dashboard development, data storytelling and business recommendations.

## Dashboard

**Executive Overview**

![Executive Overview](images/executive-overview.png)

**Sales, Product and Store Performance**

![Sales, Product and Store Performance](images/sales-product-store-performance.png)

**Time and Customer Purchasing Analysis**

![Time and Customer Purchasing Analysis](images/time-customer-purchasing-analysis.png)

## Business Problem

A coffee shop chain with three store locations needed a clearer picture of its sales drivers: when demand is strongest, which products and stores perform best, and where there are opportunities to improve revenue and product mix.

## Key Questions

- How much revenue, sales volume and transaction activity does the business generate?
- Which products and categories lead or lag in sales and revenue?
- Which stores generate the most revenue and highest transaction value?
- How do sales vary by day, hour, time period and weekday versus weekend?

## Scope & Data

- Approximately **149,000 transaction records** in one cleaned transaction-level table.
- Period: January–June 2023.
- Locations: Hell's Kitchen, Astoria and Lower Manhattan.
- Fields included transaction date/time, store, product, category, quantity, unit price, revenue and revenue band.

## Methodology

1. Prepared the transaction-level dataset in Power BI and created derived fields for revenue, time period, weekday/weekend and revenue band.
2. Built DAX measures for core performance indicators.
3. Designed a three-page interactive dashboard: **Executive Overview**, **Sales Performance**, and **Time and Customer Purchasing Analysis**.
4. Added slicers for store location, product category, day type and date, with page navigation.
5. Summarised findings and recommendations for stakeholders.

## Selected DAX

### Calculated column

```dax
Revenue = Sales[transaction_qty] * Sales[unit_price]
```

### Measures

```dax
Total Revenue = SUM(Sales[Revenue])

Total Transactions = DISTINCTCOUNT(Sales[transaction_id])

Total Sales Volume = SUM(Sales[transaction_qty])

Average Transaction Value =
DIVIDE([Total Revenue], [Total Transactions])

Average Units per Transaction =
DIVIDE([Total Sales Volume], [Total Transactions])

Revenue Contribution % =
DIVIDE(
    [Total Revenue],
    CALCULATE([Total Revenue], ALL(Sales[product_category]))
)

Distinct Products = DISTINCTCOUNT(Sales[product_detail])
```

## Key Metrics

| Metric | Result |
|---|---:|
| Total revenue | $698.81K |
| Transactions | 149K |
| Units sold | 214K |
| Average transaction value | $4.69 |
| Average units per transaction | 1.44 |

## Key Insights

- Revenue fluctuated across the six months but showed an overall upward trend.
- Coffee (approximately $270K, 38.63%) and tea (approximately $196K, 28.11%) contributed about 66.74% of total revenue.
- Sustainably Grown Organic Large and Dark Chocolate Large were among the leading revenue products, followed by Latte Regular and Cappuccino Large.
- Hell's Kitchen generated the highest revenue, followed by Astoria and Lower Manhattan. Lower Manhattan had the highest average transaction value.
- The morning rush, typically 8 AM–10 AM, generated the most revenue; night-time generated the least.
- Weekdays generated substantially more revenue than weekends.
- Most transactions fell in the low-revenue band, and units per transaction were similar across stores.

## Recommendations

- Protect coffee and tea availability and prepare high-volume drinks ahead of the morning rush.
- Shift staffing toward peak hours and consider targeted promotions during quieter periods.
- Encourage complementary bakery purchases to increase average transaction value.
- Feature leading products prominently on the menu.
- Use discounts, placement and cashier prompts to support slower-moving products.
- Share successful upselling and combo practices across stores.

## Deliverables

- [Three-page interactive Power BI dashboard (.pbix)](files/Coffee_Shop_Sales_Dashboard.pbix), also on [Google Drive](https://drive.google.com/file/d/1IYjefuU3HrHzFxTppnEwHXnRVIH0j3XP/view?usp=sharing)
- [DAX measures](dax/measures.dax)
- [Presentation of findings and business recommendations (PowerPoint)](files/Coffee_Shop_Sales_Presentation.pptx)
