-- Drop existing table
IF OBJECT_ID('dbo.FactSalesSummary', 'U') IS NOT NULL
    DROP TABLE dbo.FactSalesSummary;
GO


-- Create FactSalesSummary table
CREATE TABLE dbo.FactSalesSummary
(
    SummaryDate DATE NOT NULL,
    ProductCategory VARCHAR(100) NOT NULL,
    TotalTransactions INT NOT NULL,
    TotalRevenue DECIMAL(18, 2) NOT NULL,
    AverageOrderValue DECIMAL(18, 2) NOT NULL,
    ETL_LoadTimestamp DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT PK_FactSalesSummary
        PRIMARY KEY (SummaryDate, ProductCategory)
);
GO


-- Load aggregated sales data
INSERT INTO dbo.FactSalesSummary
(
    SummaryDate,
    ProductCategory,
    TotalTransactions,
    TotalRevenue,
    AverageOrderValue
)
SELECT
    CAST(transaction_date AS DATE) AS SummaryDate,
    product_category AS ProductCategory,
    COUNT(*) AS TotalTransactions,
    SUM(amount) AS TotalRevenue,
    AVG(amount) AS AverageOrderValue
FROM dbo.StagingSales
WHERE amount > 0
    AND transaction_date IS NOT NULL
    AND product_category IS NOT NULL
GROUP BY
    CAST(transaction_date AS DATE),
    product_category;
GO