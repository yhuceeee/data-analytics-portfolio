--Create stored procedures
CREATE PROCEDURE GetCustomerSegments
	@EmploymentStatus NVARCHAR(50),
	@DateCriteria DATE,
	@TransDescription NVARCHAR(50)
AS
--Extract student customers with salaries

WITH Salaries AS(SELECT c.Account_Number,
				t.TransactionID,
				t.TransactionDate,
				t.Transaction_Amount,
				t.TransDescription
	FROM [dbo].[Customers ] AS c
	INNER JOIN [dbo].[transaction] AS t
	ON c.Account_Number = t.AccountNumber
	WHERE c.Employment_Status = @EmploymentStatus 
	AND LOWER(t.TransDescription) LIKE '%' + @TransDescription + '%' 
	AND t.TransactionDate >= DATEADD(MONTH, -12, @DateCriteria)
	AND t.TransactionType = 'Credit'
	),
	--1. Recency: How recently a customer received salary into their bank account
	--2. Frequency: How often a customer received salary into their bank account
	--3. Monetary Value: How much the customer has received in salary (annually in the last one year)
	
	--Calculate RFM Values
	RFM AS(
	SELECT Account_Number,
			MAX(TransactionDate) AS LastTransactionDate,
			DATEDIFF(MONTH, MAX(TransactionDate), @DateCriteria) AS Recency,
			COUNT(TransactionID) AS Frequency,
			AVG(Transaction_Amount) AS MonetaryValue
	FROM Salaries
	GROUP BY Account_Number
	HAVING AVG(Transaction_Amount) >= 200000
	),
	--SELECT MIN(MonetaryValue) AS MinSalary,
	--	MAX(MonetaryValue) AS MaxSalary,
	--	AVG(MonetaryValue) AS AvgSalary
    --FROM RFM

	--Assign RFM scores to each customer
	RFM_Scores AS(
	SELECT Account_Number,
		   LastTransactionDate,
		   Recency,
		   Frequency,
		   MonetaryValue,
		   --Score customers based on their Recency
			CASE 
				WHEN Recency = 0 THEN 10
				WHEN Recency < 3 THEN 7
				WHEN Recency < 5 THEN 4
				ELSE 1
			END AS R_Score,
			--Score customers based on their frequency
			CASE
				WHEN Frequency = 12 THEN 10
				WHEN Frequency >= 9 THEN 7
				WHEN Frequency >= 6 THEN 4
				ELSE 1
			END AS F_Score,
			--Score customers based on their MonetaryValue
			CASE
				WHEN MonetaryValue > 600000 THEN 10
				WHEN MonetaryValue > 400000 THEN 7
				WHEN MonetaryValue BETWEEN 300000 AND 400000 THEN 4
				ELSE 1
			END AS MV_Score
		FROM RFM
		),

		--Segment each customers based on their RFM score
		Segment AS (
		SELECT Account_Number,
			LastTransactionDate,
			Recency,
			Frequency,
			MonetaryValue,
			CAST((R_Score + F_Score + MV_Score) AS FLOAT)/30 AS RFM_Segment,
			--Calculate RFM scores
			CASE  -- Group salaries based on Monetary Value
				WHEN MonetaryValue > 600000 THEN 'Above 600k'
				WHEN MonetaryValue BETWEEN 400000 AND 600000 THEN '400-600k'
				WHEN MonetaryValue BETWEEN 300000 AND 400000 THEN '300-400K'
				ELSE '200-300K'
			END AS SalaryRange,
			--Customer Segmentation
			CASE
				WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT)/30 > 0.8 THEN 'Tier 1 Customers'
				WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT)/30 >= 0.6 THEN 'Tier 2 Customers'
				WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT)/30 >= 0.5 THEN 'Tier 3 Customers'
				ELSE 'Tier 4 Customers'
			END AS Segments
       
        FROM RFM_Scores
		)

		--Retrieve final Values
       SELECT S.Account_Number,
			   C.Contact_Email,
			   LastTransactionDate,
			   Recency AS MonthSinceLastSalary,
			   Frequency AS SalariesReceived,
			   MonetaryValue AS AverageSalary,
			   SalaryRange,
			   Segments
		FROM Segment S
		LEFT JOIN [dbo].[Customers ] C
		ON S.Account_Number = C.Account_Number


GO

EXEC GetCustomerSegments
	@EmploymentStatus = 'Student',
	@DateCriteria = '2023-08-31',
	@TransDescription = 'Salary';
