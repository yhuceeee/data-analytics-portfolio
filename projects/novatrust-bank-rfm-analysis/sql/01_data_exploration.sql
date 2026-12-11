--Explore Customers Table
SELECT COUNT(Account_Number) AS count
FROM [dbo].[Customers ]

--Check for Null values
SELECT
	*
	FROM [dbo].[Customers ] c
	WHERE c.Account_Number IS NULL
	OR c.Account_Open_Date IS NULL
	OR c.Account_Type IS NULL
	OR c.Contact_Email IS NULL
	OR c.Contact_Phone IS NULL
	OR c.CustomerID IS NULL
	OR c.DateOfBirth IS NULL
	OR c.Employment_Status IS NULL
	OR c.FirstName IS NULL
	OR c.LastName IS NULL

	--Check for Duplicates
	SELECT Account_Number,COUNT(*) AS counts
	FROM [dbo].[Customers]
	GROUP BY Account_Number
	HAVING COUNT(*) > 1

	--Check Employment Status
	SELECT Employment_Status, COUNT(*) AS count
	FROM [dbo].[Customers ]
	GROUP BY Employment_Status

	--Explore Transactions table
	SELECT TOP 10 *
	FROM [dbo].[transaction]

	--Check for most recent and oldest transaction date
	SELECT MAX(TransactionDate) AS MaxDate, MIN(TransactionDate) AS MinDate
	FROM [dbo].[transaction]

	--Check for Max and Min Transaction Amount
	SELECT MIN(Transaction_Amount) MinTransaction, MAX(Transaction_Amount) MaxTransaction
	FROM [dbo].[transaction]

	--Check for no of debit and credit transactions
	SELECT TransactionType, COUNT(*) no_of_transaction_types
	FROM [dbo].[transaction]
	GROUP BY TransactionType
	
	SELECT * 
	FROM [dbo].[transaction]
