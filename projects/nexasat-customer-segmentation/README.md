# NexaSat — Customer Segmentation and Churn Analysis

**Industry:** Telecommunications  
**Tool:** PostgreSQL  
**Skills:** Data cleaning, exploratory data analysis, customer lifetime value (CLV) modelling, customer segmentation, campaign targeting and PL/pgSQL functions.

## Business Problem

NexaSat, a fictional telecommunications provider, wanted to improve up-selling and cross-selling across its existing customer base. A one-size-fits-all offer strategy was not sufficiently targeted. The business needed to understand customer value and identify who should receive retention discounts, plan upgrades or additional services.

The project uses customer lifetime value segmentation to support more relevant offers, focus marketing resources and strengthen customer loyalty.

## Objectives

- Understand customer, revenue and churn patterns across plan types and plan levels.
- Estimate the value of active customers and group them into useful segments.
- Identify customers for targeted cross-selling and up-selling campaigns.
- Make campaign targeting reusable through stored functions.

## Scope & Data

One customer-level table with 14 fields, including customer ID, demographics, dependents, senior-citizen status, call duration, data usage, plan type and level, monthly bill, tenure, multiple-line status, tech support and churn flag.

Churned customers were included in exploratory analysis. Segmentation and campaign targeting were limited to active customers. Predictive churn modelling and campaign performance tracking were outside scope.

### Plan Structure

| Plan | Pricing and features |
|---|---|
| Prepaid Premium | Flat rate of 126; includes tech support and one extra line; 24-month lock-in |
| Prepaid Basic | Flat rate of 80; tech support +8 and extra line +12 |
| Postpaid Premium | Pay as used; includes tech support and one extra line; 12-month lock-in |
| Postpaid Basic | Pay as used; tech support +8 and extra line +12 |

## Methodology

1. **Data quality:** Checked duplicates and null values across all 14 fields.
2. **Exploratory analysis:** Examined active users, revenue, revenue by plan level, churn by plan type and level, tenure, ARPU, call duration and data usage.
3. **Tenure analysis:** Grouped customers into 0–6, 7–12, 13–24 and 25+ month bands and calculated churn rates by plan level.
4. **CLV calculation:** Calculated CLV for active customers as monthly bill multiplied by tenure.
5. **Weighted CLV score:** Combined monthly bill, tenure, call duration, data usage and premium-plan membership.
6. **Segmentation:** Used score percentiles to create four customer segments.
7. **Segment profiling:** Compared bills, tenure, service uptake and revenue across segments.
8. **Campaign targeting:** Built customer lists for four cross-sell and up-sell opportunities.
9. **Automation:** Packaged campaign targeting logic into reusable PL/pgSQL functions.

## Key Metrics & Logic

| Metric | Definition |
|---|---|
| ARPU | Average monthly bill of active customers |
| CLV | Monthly bill amount × tenure in months |
| CLV score | 0.4 × monthly bill + 0.3 × tenure + 0.1 × call duration + 0.1 × data usage + 0.1 × premium-plan flag |
| Churn rate | Churned customers ÷ total customers × 100 |
| Segment revenue | Sum of monthly bill × tenure within each segment |

### Segment thresholds

| Segment | CLV score |
|---|---|
| High Value | Above 85th percentile |
| Moderate Value | 50th–85th percentile |
| Low Value | 25th–50th percentile |
| Churn Risk | Below 25th percentile |

## Selected PostgreSQL Queries

### Churn rate by plan level and tenure group

```sql
SELECT
    plan_level,
    CASE
        WHEN tenure_months BETWEEN 0 AND 6 THEN '0-6 months'
        WHEN tenure_months BETWEEN 7 AND 12 THEN '7-12 months'
        WHEN tenure_months BETWEEN 13 AND 24 THEN '13-24 months'
        ELSE '25+ months'
    END AS tenure_group,
    COUNT(*) FILTER (WHERE churn = 1) * 100.0 / COUNT(*) AS churn_rate_percentage
FROM nexa_sat
GROUP BY plan_level, tenure_group
ORDER BY plan_level, tenure_group;
```

### CLV and weighted CLV score

```sql
UPDATE existing_users
SET clv = monthly_bill_amount * tenure_months;

UPDATE existing_users
SET clv_score =
    (0.4 * monthly_bill_amount) +
    (0.3 * tenure_months) +
    (0.1 * call_duration) +
    (0.1 * data_usage) +
    (0.1 * CASE WHEN plan_level = 'premium' THEN 1 ELSE 0 END);
```

### Percentile-based segmentation

```sql
UPDATE existing_users
SET clv_segments =
    CASE
        WHEN clv_score > (
            SELECT percentile_cont(0.85)
            WITHIN GROUP (ORDER BY clv_score)
            FROM existing_users
        ) THEN 'High Value'
        WHEN clv_score >= (
            SELECT percentile_cont(0.50)
            WITHIN GROUP (ORDER BY clv_score)
            FROM existing_users
        ) THEN 'Moderate Value'
        WHEN clv_score >= (
            SELECT percentile_cont(0.25)
            WITHIN GROUP (ORDER BY clv_score)
            FROM existing_users
        ) THEN 'Low Value'
        ELSE 'Churn Risk'
    END;
```

### Reusable premium-discount target function

```sql
CREATE FUNCTION churn_risk_discount()
RETURNS TABLE (customer_id VARCHAR(50))
AS $$
BEGIN
    RETURN QUERY
    SELECT eu.customer_id
    FROM existing_users eu
    WHERE eu.clv_segments = 'Churn Risk'
      AND eu.plan_level = 'Basic';
END
$$ LANGUAGE plpgsql;
```

## Campaign Opportunities

| Campaign | Type | Target |
|---|---|---|
| Tech support for senior citizens | Cross-sell | Senior citizens without dependents or tech support in Churn Risk / Low Value |
| Multiple lines for families | Cross-sell | Basic-plan customers with a partner or dependents and only one line |
| Premium discount | Up-sell / retention | Basic-plan customers in the Churn Risk segment |
| Premium upgrade | Up-sell | High / Moderate Value Basic customers with monthly bills above 150 |

## Recommendations

- Offer discounted Premium upgrades to at-risk Basic customers.
- Move high-spending Basic customers to Premium to increase ARPU.
- Offer tech support to senior citizens who may benefit from additional assistance.
- Promote multiple-line packages to customers with partners or dependents.
- Refresh target lists regularly through the stored functions.

## Deliverables

- SQL analysis covering data quality, EDA, CLV modelling and segmentation.
- Reusable PL/pgSQL campaign-targeting function(s).
- Presentation summary: source file was attached in the original Notion project and is not yet included as a GitHub download.

## Notes

The project description and selected SQL examples have been migrated from the Notion portfolio. The complete original SQL script and presentation should be added when the source files are available for export.
