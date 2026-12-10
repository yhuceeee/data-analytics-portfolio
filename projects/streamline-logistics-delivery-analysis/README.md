# Streamline Logistics — Delivery Performance Analysis

**Industry:** Logistics / Delivery Operations  
**Tools:** Microsoft Excel (formulas, PivotTables, PivotCharts, slicers and dashboard design)  
**Skills:** Data preparation, descriptive analysis, root-cause analysis, KPI design, dashboard development and business recommendations.

## Business Problem

Streamline Logistics was experiencing a growing backlog of undelivered orders and recurring delivery delays. Management needed to understand the size of the backlog, where delays originated and whether delays were affecting customer satisfaction, so it could take targeted action.

## Key Questions

- How many orders are backlogged, and what is the average delivery delay?
- Which delivery zone has the highest average delay?
- How does delay relate to customer feedback?
- Which drivers and routes have the highest average delays?
- Are some vehicle types associated with higher delays?
- How do Expedited Rules compare with Custom and Standard Rules?

## Scope & Data

- **1,500 delivery orders**, covering 1–8 September 2023.
- 100 drivers, 5 cities, 5 routes, 3 delivery zones, 3 vehicle types and 3 allocation rules.
- Fields included order ID, address/city, order and tracking timestamps, status, driver, vehicle, delivery time, delay, feedback, route, zone and allocation rule.

## Methodology

1. Converted the source data into an Excel table and added helper columns to extract city and date/time components.
2. Used formulas to calculate backlog, average delay, delay by zone, feedback distribution and orders by allocation rule.
3. Used PivotTables to investigate feedback, drivers, routes, vehicles and allocation rules.
4. Built an interactive dashboard with PivotCharts and slicers for order day, status and delivery zone.
5. Documented findings and recommendations for management.

## Selected Excel Formulas

| Purpose | Formula |
|---|---|
| Delivery city | `=RIGHT(data[@[Delivery Address]],5)` |
| Order year | `=TEXT(data[@[Order Timestamp]],"YYYY")` |
| Order month | `=TEXT(data[@[Order Timestamp]],"MMM")` |
| Order day | `=TEXT(data[@[Order Timestamp]],"DD")` |
| Order hour | `=TEXT(data[@[Order Timestamp]],"HH")` |
| Backlogged orders | `=COUNTIF('Delivery data'!I:I,"In Progress")` |
| Average delay | `=AVERAGE('Delivery data'!N:N)` |
| Average delay by zone | `=AVERAGEIF('Delivery data'!$Q:$Q,B10,'Delivery data'!$N:$N)` |
| Feedback count | `=COUNTIF('Delivery data'!$O:$O,B30)` |
| Orders by allocation rule | `=COUNTIF('Delivery data'!$R:$R,B50)` |
| Average delay by feedback | `=AVERAGEIF('Delivery data'!$O:$O,B11,'Delivery data'!$N:$N)` |

## Key Metrics

| Metric | Result |
|---|---:|
| Total orders | 1,500 |
| Backlogged (In Progress) | 767 |
| Completed | 733 |
| Average delivery time | 151.77 minutes |
| Average delay | 14.51 minutes |

## Key Insights

- 767 of 1,500 orders (approximately 51%) were still in progress.
- Average delivery delay was approximately 14.51 minutes per order.
- Orders with positive feedback had a slightly higher average delay (14.73 minutes) than orders with negative feedback (14.59 minutes), suggesting that factors beyond delay may influence feedback.
- Drivers D86 (20.73 minutes), D44 (19.33 minutes) and D29 (18.93 minutes) had the highest average delays.
- Route3, Route1 and Route2 had the highest average delays; Route5 had the lowest (13.69 minutes).
- Bike C had the highest average delay (14.81 minutes), while Van A had the lowest (14.15 minutes).
- Expedited Rules had the highest average delay (15.03 minutes), compared with Custom (14.30 minutes) and Standard (14.23 minutes).
- Zone2 had the highest average delay among zones; CityE had the highest among cities (15.29 minutes).

## Recommendations

- Allocate additional resources to clear and prevent backlog growth.
- Support consistently delayed drivers through training, route-planning tools or vehicle checks.
- Review high-delay routes for traffic, timing and distance.
- Reassess vehicle allocation, especially use of Bike C on longer routes or bulkier deliveries.
- Review Expedited Rules to ensure they reduce delays in practice.
- Keep customers informed about order status and expected delays.

## Deliverables

- Cleaned and structured Excel delivery dataset.
- Preliminary and deep-dive analysis sheets.
- Interactive Excel dashboard.
- [PowerPoint: Insights and Recommendations](#) — original presentation was attached in Notion and is not yet included as a GitHub download.

*The original dataset and dashboard screenshot were attached to the Notion project. Add the source workbook and presentation files to this folder when exporting the original deliverables.*
