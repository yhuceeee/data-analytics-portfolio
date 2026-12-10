-- NovaTrust Bank: Former Student Customer RFM Analysis
-- Microsoft SQL Server (T-SQL)
-- Queries transcribed from the Notion project documentation.
-- This is a set of documented excerpts, not the complete original SQL script.

-- 1. Check for duplicate account numbers
SELECT
    Account_Number,
    COUNT(*) AS counts
FROM dbo.Customers
GROUP BY Account_Number
HAVING COUNT(*) > 1;

-- 2. Extract salary credits and calculate RFM values
WITH Salaries AS (
    SELECT
        c.Account_Number,
        t.TransactionID,
        t.TransactionDate,
        t.Transaction_Amount
    FROM dbo.Customers AS c
    INNER JOIN dbo.[transaction] AS t
        ON c.Account_Number = t.AccountNumber
    WHERE c.Employment_Status = 'Student'
      AND LOWER(t.TransDescription) LIKE '%salary%'
      AND t.TransactionDate >= DATEADD(MONTH, -12, '2023-08-31')
      AND t.TransactionType = 'Credit'
),
RFM AS (
    SELECT
        Account_Number,
        MAX(TransactionDate) AS LastTransactionDate,
        DATEDIFF(MONTH, MAX(TransactionDate), '2023-08-31') AS Recency,
        COUNT(TransactionID) AS Frequency,
        AVG(Transaction_Amount) AS MonetaryValue
    FROM Salaries
    GROUP BY Account_Number
    HAVING AVG(Transaction_Amount) >= 200000
)
SELECT *
FROM RFM;

-- 3. Assign an RFM segment after the R, F and M scores have been calculated
SELECT
    CASE
        WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 > 0.8
            THEN 'Tier 1 Customers'
        WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 >= 0.6
            THEN 'Tier 2 Customers'
        WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 >= 0.5
            THEN 'Tier 3 Customers'
        ELSE 'Tier 4 Customers'
    END AS Segments
FROM dbo.CustomerRFMScore; -- Replace with the actual scoring table or CTE from the full project script.

-- 4. Run the parameterised stored procedure
EXEC GetCustomerSegments
    @EmploymentStatus = 'Student',
    @DateCriteria = '2023-08-31',
    @TransDescription = 'Salary';
