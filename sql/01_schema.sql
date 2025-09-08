CREATE SCHEMA stg;
GO

CREATE TABLE stg.customers_raw (
    customer_id   INT NULL,
    first_name    NVARCHAR(100) NULL,
    last_name     NVARCHAR(100) NULL,
    email         NVARCHAR(200) NULL,
    signup_date   NVARCHAR(50) NULL,
    country       NVARCHAR(10) NULL,
    load_ts       DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.customers (
    customer_id   INT NOT NULL PRIMARY KEY,
    first_name    NVARCHAR(100) NOT NULL,
    last_name     NVARCHAR(100) NOT NULL,
    email         NVARCHAR(200) NULL,
    signup_date   DATE NULL,
    country       NVARCHAR(10) NULL,
    updated_ts    DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

SELECT TOP 10 *
FROM stg.customers_raw
GO

CREATE OR ALTER PROCEDURE dbo.usp_upsert_customers
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cleaned AS (
        SELECT
            TRY_CAST(NULLIF(LTRIM(RTRIM(customer_id)), '') AS INT) AS customer_id,
            NULLIF(LTRIM(RTRIM(first_name)), '') AS first_name,
            NULLIF(LTRIM(RTRIM(last_name)), '') AS last_name,
            CASE 
                WHEN email IS NULL OR LTRIM(RTRIM(email)) = '' OR CHARINDEX('@', email) = 0 THEN NULL
                ELSE LOWER(LTRIM(RTRIM(email)))
            END AS email,
            TRY_CONVERT(DATE, signup_date, 23) AS signup_date,
            UPPER(NULLIF(LTRIM(RTRIM(country)), '')) AS country
        FROM stg.customers_raw
    ),
    dedup AS (
        SELECT *
        FROM (
            SELECT c.*,
                   ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY (SELECT 1)) AS rn
            FROM cleaned c
            WHERE customer_id IS NOT NULL
              AND first_name IS NOT NULL
              AND last_name IS NOT NULL
        ) x
        WHERE rn = 1
    )
    MERGE dbo.customers AS tgt
    USING dedup AS src
       ON tgt.customer_id = src.customer_id
    WHEN MATCHED THEN UPDATE SET
        tgt.first_name = src.first_name,
        tgt.last_name  = src.last_name,
        tgt.email      = src.email,
        tgt.signup_date= src.signup_date,
        tgt.country    = src.country,
        tgt.updated_ts = SYSDATETIME()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT (customer_id, first_name, last_name, email, signup_date, country)
        VALUES (src.customer_id, src.first_name, src.last_name, src.email, src.signup_date, src.country);
END
GO

EXEC dbo.usp_upsert_customers

SELECT TOP 10 *
FROM dbo.customers
GO

SELECT COUNT(*) AS total_filas FROM dbo.customers;
SELECT TOP 10 * FROM dbo.customers ORDER BY updated_ts DESC;
