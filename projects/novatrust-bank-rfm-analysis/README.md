# NovaTrust Bank — Identifying Former Student Customers for Targeted Offerings

**Industry:** Banking  
**Tool:** Microsoft SQL Server (T-SQL)  
**Skills:** Data exploration, data quality checks, CTEs, RFM modelling, customer segmentation and stored procedures.

## Business Context

NovaTrust Bank is a fictional full-service bank founded in 2005 in Lagos, Nigeria. It offers checking and savings accounts, loans, cards, investments and digital banking services.

## Business Problem

Many customers opened student accounts while at university and continued using them after graduation and entering employment. The bank wanted to identify former student customers who now receive regular salary payments, so it could introduce relevant products for working professionals.

The marketing team focused on customers with at least 10 salary deposits above ₦200,000 in the preceding year. Retaining and growing existing customer relationships offered an opportunity to expand product adoption without relying solely on new customer acquisition.

## Objectives

- Identify accounts opened while customers were students that now receive regular salary inflows.
- Segment customers by salary amount and payment frequency.
- Recommend tailored engagement strategies for each segment.
- Make the analysis reusable for other customer groups and reference dates.

## Scope & Data

Two tables were used:

- **Customers:** customer ID, name, date of birth, contact details, account type, account opening date, account number and employment status at account opening.
- **Transactions:** transaction ID, account number, transaction date, transaction type, amount and description.

The analysis covered the 12 months up to 31 August 2023. It filtered for customers whose employment status at account opening was Student, credit transactions with descriptions containing “salary”, and average salary of at least ₦200,000. Campaign execution and response tracking were out of scope.

## Methodology

1. Explored customer and transaction records.
2. Checked customer fields for null values and account numbers for duplicates.
3. Profiled transaction dates, amounts and debit/credit distributions.
4. Joined customer and transaction data and isolated salary credits in the 12-month period.
5. Calculated Recency, Frequency and Monetary value for each account.
6. Scored each RFM dimension on a 1–10 scale.
7. Combined scores and grouped customers into four tiers and salary ranges.
8. Joined the segment output to customer details to provide a marketing-ready list.
9. Created a parameterised stored procedure, `GetCustomerSegments`, to rerun the analysis.

## RFM Definitions

| Dimension | Definition |
|---|---|
| Recency | Months between the last salary date and 31 August 2023 |
| Frequency | Number of salary credits received in the 12 months |
| Monetary | Average salary amount received |
| RFM score | (R score + F score + M score) ÷ 30 |

### Scoring guide

| Score | Recency (months since salary) | Frequency (salary deposits) | Average salary |
|---:|---|---|---|
| 10 | 0 | 12 | Above ₦600,000 |
| 7 | Less than 3 | 9–11 | Above ₦400,000 |
| 4 | Less than 5 | 6–8 | ₦300,000–₦400,000 |
| 1 | 5 or more | Fewer than 6 | Below ₦300,000 |

### Customer tiers

| Segment | RFM score |
|---|---|
| Tier 1 | Above 0.8 |
| Tier 2 | 0.6–0.8 |
| Tier 3 | 0.5–0.6 |
| Tier 4 | Below 0.5 |

## Selected SQL Server Queries

### Duplicate account-number check

```sql
SELECT Account_Number, COUNT(*) AS counts
FROM [dbo].[Customers]
GROUP BY Account_Number
HAVING COUNT(*) > 1;
```

### Salary extraction and RFM calculation

```sql
WITH Salaries AS (
    SELECT
        c.Account_Number,
        t.TransactionID,
        t.TransactionDate,
        t.Transaction_Amount
    FROM [dbo].[Customers] AS c
    INNER JOIN [dbo].[transaction] AS t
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
SELECT * FROM RFM;
```

### RFM tier assignment

```sql
CASE
    WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 > 0.8
        THEN 'Tier 1 Customers'
    WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 >= 0.6
        THEN 'Tier 2 Customers'
    WHEN CAST((R_Score + F_Score + MV_Score) AS FLOAT) / 30 >= 0.5
        THEN 'Tier 3 Customers'
    ELSE 'Tier 4 Customers'
END AS Segments
```

### Run the parameterised procedure

```sql
EXEC GetCustomerSegments
    @EmploymentStatus = 'Student',
    @DateCriteria = '2023-08-31',
    @TransDescription = 'Salary';
```

## Results

The analysis identified **1,364 former student customers** receiving regular salary payments.

| Segment | RFM score | Customers | Profile |
|---|---:|---:|---|
| Tier 1 | 80% and above | 120 | Most valuable and engaged; likely to be interested in products for working professionals |
| Tier 2 | 60%–80% | 363 | Valuable early-career customers with potential financial goals |
| Tier 3 | 50%–60% | 571 | Active customers who may benefit from deeper engagement |
| Tier 4 | Below 50% | 310 | Lower scores; may need more affordable or supportive offerings |

The output included account number, contact email, last salary date, months since last salary, salary count, average salary, salary range and segment tier.

## Presentation Slides

![Presentation slide 1](images/presentation-slide-1.png)

![Presentation slide 2](images/presentation-slide-2.png)

![Presentation slide 3](images/presentation-slide-3.png)

![Presentation slide 4](images/presentation-slide-4.png)

## Recommendations

- **Tier 1:** Prioritise premium products and services designed for working professionals.
- **Tier 2:** Offer tailored loans, salary advances and referral incentives.
- **Tier 3:** Provide information about professional banking products and financial management.
- **Tier 4:** Consider affordable products and personalised financial guidance.
- Update employment status when salary patterns indicate a change and rerun the stored procedure periodically.

## Deliverables

- [Data exploration and quality-check SQL](sql/01_data_exploration.sql)
- [RFM segmentation queries using CTEs](sql/02_rfm_segmentation.sql)
- [Parameterised stored procedure](sql/03_stored_procedure.sql)
- [Selected query examples](sql/rfm-analysis-examples.sql)
- [Presentation: customer segments and engagement strategies](https://docs.google.com/presentation/d/1Sdm_PXeKDQCBkjkWHJqXKkdm57ZrBBO3b2N37GF6EDI/edit?usp=sharing)

*This is a fictional bank case study. The customer counts and analysis results are those documented in the project.*
