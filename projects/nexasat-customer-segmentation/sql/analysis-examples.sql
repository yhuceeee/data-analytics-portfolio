-- NexaSat Customer Segmentation and Churn Analysis
-- PostgreSQL examples transcribed from the Notion project documentation.
-- These are documented excerpts, not a complete original project script.

-- 1. Churn rate by plan level and tenure group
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

-- 2. Calculate CLV and weighted CLV score for active customers
UPDATE existing_users
SET clv = monthly_bill_amount * tenure_months;

UPDATE existing_users
SET clv_score =
    (0.4 * monthly_bill_amount) +
    (0.3 * tenure_months) +
    (0.1 * call_duration) +
    (0.1 * data_usage) +
    (0.1 * CASE WHEN plan_level = 'premium' THEN 1 ELSE 0 END);

-- 3. Assign percentile-based CLV segments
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

-- 4. Reusable target list: Basic-plan customers in the Churn Risk segment
CREATE OR REPLACE FUNCTION churn_risk_discount()
RETURNS TABLE (customer_id VARCHAR(50))
AS $$
BEGIN
    RETURN QUERY
    SELECT eu.customer_id
    FROM existing_users AS eu
    WHERE eu.clv_segments = 'Churn Risk'
      AND eu.plan_level = 'Basic';
END;
$$ LANGUAGE plpgsql;
