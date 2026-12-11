--create table in the schema
CREATE TABLE "Nexa_Sat".nexa_sat(
	customer_id VARCHAR(50),
	gender VARCHAR(10),
	partner VARCHAR(3),
	dependents VARCHAR(3),
	senior_citizen INT,
	call_duration FLOAT,
	data_usage FLOAT,
	plan_type VARCHAR(20),
	plan_level VARCHAR(20),
	monthly_bill_amount FLOAT,
	tenure_months INT,
	multiple_lines VARCHAR(3),
	tech_support VARCHAR(3),
	churn INT
);

SELECT * FROM "Nexa_Sat".nexa_sat;

--confirm current schema
SELECT current_schema();

--set path for queries
SET search_path TO "Nexa_Sat";

--view data
SELECT * 
FROM nexa_sat;

--DATA CLEANING
--check for duplicates
SELECT customer_id, gender, partner, dependents,
	senior_citizen, call_duration, data_usage,
	plan_type, plan_level, monthly_bill_amount,
	tenure_months, multiple_lines, tech_support,
	churn
FROM nexa_sat
GROUP BY customer_id, gender, partner, dependents,
	senior_citizen, call_duration, data_usage,
	plan_type, plan_level, monthly_bill_amount,
	tenure_months, multiple_lines, tech_support,
	churn 
HAVING COUNT(*) > 1;--this filters out rows that are duplicates	

--check for null values
SELECT * 
FROM nexa_sat
WHERE customer_id IS NULL
OR gender IS NULL
OR partner IS NULL
OR dependents IS NULL
OR senior_citizen IS NULL
OR call_duration IS NULL
OR data_usage IS NULL
OR plan_type IS NULL
OR plan_level IS NULL
OR monthly_bill_amount IS NULL
OR tenure_months IS NULL
OR multiple_lines IS NULL
OR tech_support IS NULL
OR churn IS NULL;

--EDA
--total users 
SELECT COUNT(customer_id) AS current_users
FROM nexa_sat
WHERE churn = 0;

--total no of users by plan level
SELECT plan_level, COUNT(customer_id) AS total_users
FROM nexa_sat
WHERE churn = 0
GROUP BY plan_level;

--total revenue
SELECT ROUND(SUM(monthly_bill_amount::NUMERIC),2) AS revenue
FROM nexa_sat;

--revenue by plan level
SELECT plan_level, ROUND(SUM(monthly_bill_amount::NUMERIC),2) AS revenue
FROM nexa_sat
GROUP BY 1
ORDER BY 2;

--churn count by plan type and plan level
SELECT plan_level,
	plan_type,
	COUNT(*) AS total_customers,
	SUM(churn) AS churn_count
FROM nexa_sat
GROUP BY 1,2
ORDER BY 1;

--average tenure by plan_level
SELECT plan_level, ROUND(AVG(tenure_months),2) AS avg_tenure
FROM nexa_sat
GROUP BY 1;

--average revenue per user by plan level and plan type
SELECT
	plan_level,
	plan_type,
	ROUND(AVG(monthly_bill_amount::NUMERIC),2) AS avg_revenue
FROM nexa_sat
GROUP BY 1,2
ORDER BY 3 DESC;

--distribution of customers by tenure group
SELECT
	CASE
		WHEN tenure_months BETWEEN 0 AND 6 THEN '0-6 months'
		WHEN tenure_months BETWEEN 7 AND 12 THEN '7-12 months'
		WHEN tenure_months BETWEEN 13 AND 24 THEN '13-24 months'
		ELSE '25+ months'
	END AS tenure_group,
	COUNT(*) AS customer_count
FROM nexa_sat
GROUP BY tenure_group
ORDER BY customer_count;

--churn rate by tenure group, plan_level
SELECT
	plan_level,
	CASE
		WHEN tenure_months BETWEEN 0 AND 6 THEN '0-6 months'
		WHEN tenure_months BETWEEN 7 AND 12 THEN '7-12 months'
		WHEN tenure_months BETWEEN 13 AND 24 THEN '13-24 months'
		ELSE '25+ months'
	END AS tenure_group,
	COUNT (*) FILTER (WHERE churn = 1)*100.0/COUNT (*) AS churn_rate_percentage
FROM nexa_sat
GROUP BY plan_level, tenure_group
ORDER BY plan_level, tenure_group;

--average call duration, data usage and revenue by plan_level
SELECT 
    plan_level,
    ROUND(AVG(call_duration::NUMERIC), 2) AS avg_call_duration,
    ROUND(AVG(data_usage::NUMERIC), 2) AS avg_data_usage,
    ROUND(AVG(monthly_bill_amount::NUMERIC), 2) AS avg_revenue
FROM nexa_sat
GROUP BY 1
ORDER BY 4 DESC;


--MARKETING SEGMENTS
--create table of existing users only
CREATE TABLE existing_users AS
SELECT * 
FROM nexa_sat
WHERE churn = 0;

--view new table
SELECT * 
FROM existing_users;

--calculate ARPU for existing users
SELECT ROUND(AVG(monthly_bill_amount::NUMERIC),2) AS avg_rev_per_user
FROM existing_users;

--calculate CLV and add column
ALTER TABLE existing_users
ADD COLUMN clv FLOAT;

UPDATE existing_users
SET clv = monthly_bill_amount * tenure_months;

--view new clv column
SELECT customer_id, clv
FROM existing_users;

--clv score
--monthly bill= 40% of clv_score, tenure = 30% of clv_score, call_duration = 10%, data_usage = 10%, premium user = 10% 
ALTER TABLE existing_users
ADD COLUMN clv_score NUMERIC(10,2);

UPDATE existing_users
SET clv_score = 
	(0.4 * monthly_bill_amount) +
	(0.3 * tenure_months) +
	(0.1 * call_duration) +
	(0.1 * data_usage) +
	(0.1 * CASE WHEN plan_level = 'premium' 
			THEN 1 ELSE 0 
			END);

--view new clv_score column
SELECT customer_id, clv_score
FROM existing_users;

--group users into segments based on clv_scores
ALTER TABLE existing_users
ADD COLUMN clv_segments VARCHAR(255);

UPDATE existing_users
SET clv_segments = 
			CASE
				WHEN clv_score > (SELECT percentile_cont(0.85)
									WITHIN GROUP (ORDER BY clv_score)
									FROM existing_users) THEN 'High Value'
				WHEN clv_score >= (SELECT percentile_cont(0.50)
									WITHIN GROUP (ORDER BY clv_score)
									FROM existing_users) THEN 'Moderate Value'
				WHEN clv_score >= (SELECT percentile_cont(0.25)
									WITHIN GROUP(ORDER BY clv_score)
									FROM existing_users) THEN 'Low Value'
				ELSE 'Churn Risk'
				END;

--view segments	
SELECT customer_id, clv, clv_score, clv_segments
FROM existing_users;


--ANALYZING THE SEGMENTS
--avg bills and tenure per segment
SELECT clv_segments,
	ROUND(AVG(monthly_bill_amount::INTEGER),2) AS avg_monthly_charges,
	ROUND(AVG(tenure_months::INTEGER),2) AS avg_tenure
FROM existing_users
GROUP BY 1;

--tech support and multiple lines count
SELECT clv_segments,
	ROUND(AVG(CASE
		WHEN tech_support = 'Yes' THEN 1 
		ELSE 0
	END),2) AS tech_support_percentage,
	ROUND(AVG(CASE
		WHEN multiple_lines = 'Yes' THEN 1
		ELSE 0
	END),2) AS mutiple_lines_percentage
FROM existing_users
GROUP BY 1;
	
--revenue per segment
SELECT clv_segments,
	COUNT(customer_id),
	CAST(SUM(monthly_bill_amount * tenure_months) AS NUMERIC(10,2)) AS total_revenue
FROM existing_users
GROUP by 1;


--CROSS SELLING AND UP-SELLING
--cross selling(adding an extra service to what the customer already enjoys) tech support to senior citizens
SELECT customer_id
FROM existing_users
WHERE senior_citizen = 1 --senior citizens
AND dependents = 'No' --no children or tech savvy helpers
AND tech_support = 'No' --do not already have this service
AND (clv_segments = 'Churn Risk' OR clv_segments = 'Low Value');


--cross-selling: multiple lines for partners and dependents
SELECT customer_id
FROM existing_users
WHERE multiple_lines = 'No'
AND (dependents = 'Yes' OR partner = 'Yes')
AND plan_level = 'Basic';


--upselling: premium discount for basic users with churn risk
SELECT customer_id 
FROM existing_users
WHERE clv_segments = 'Churn Risk'
AND plan_level = 'Basic';

--upselling: upgrade 'High Value' customers using the basic plan to premium plan for longer lock in periods and higher average revenue per user
SELECT plan_level,
	ROUND(AVG(monthly_bill_amount::INT),2) AS average_bill, 
	ROUND(AVG(tenure_months::INT),2) AS average_tenure
FROM existing_users
WHERE clv_segments = 'High Value'
OR clv_segments = 'Moderate Value'
GROUP BY 1;

--select basic plan customers
SELECT customer_id, monthly_bill_amount
FROM existing_users
WHERE plan_level = 'Basic'
AND (clv_segments = 'High Value' OR clv_segments = 'Moderate Value')
AND monthly_bill_amount > 150;


--CREATE STORED PROCEDURES
--senior citizens who will be offered tech support
CREATE FUNCTION tech_support_snr_citizens()
RETURNS TABLE (customer_id VARCHAR(50))
AS $$
BEGIN
	RETURN QUERY
	SELECT eu.customer_id
	FROM existing_users eu
	WHERE eu.senior_citizen = 1 --senior citizens
	AND eu.dependents = 'No' --no children or tech savvy helpers
	AND eu.tech_support = 'No' --do not already have this service
	AND (eu.clv_segments = 'Churn Risk' OR eu.clv_segments = 'Low Value');
END
$$ LANGUAGE plpgsql;

--multiple lines and discounts for partners and dependents
CREATE FUNCTION multiple_lines_partners_dependents()
RETURNS TABLE (customer_id VARCHAR (50))
AS $$
BEGIN
	RETURN QUERY
	SELECT eu.customer_id
	FROM existing_users eu
	WHERE eu.multiple_lines = 'No'
	AND (eu.dependents = 'Yes' OR eu.partner = 'Yes')
	AND eu.plan_level = 'Basic';
END
$$ LANGUAGE plpgsql;

	
--at risk customers who will be offered premium discount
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


--high usage customers who will be offered premium upgrade
CREATE FUNCTION high_usage_basic()
RETURNS TABLE (customer_id VARCHAR(50))
AS $$
BEGIN
	RETURN QUERY
	SELECT eu.customer_id
	FROM existing_users eu
	WHERE eu.plan_level = 'Basic'
	AND (eu.clv_segments = 'High Value' OR eu.clv_segments = 'Moderate Value')
	AND eu.monthly_bill_amount > 150;
END
$$ LANGUAGE plpgsql;



--USE STORED PROCEDURES
--churn risk discount
SELECT * 
FROM churn_risk_discount();

--high usage basic
SELECT * 
FROM high_usage_basic();

--tech support senior citizens
SELECT * 
FROM tech_support_snr_citizens();
		
--multiple lines for partners and dependents
SELECT * 
FROM  multiple_lines_partners_dependents();
