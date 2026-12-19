SELECT *
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
LIMIT 10;

-----------------------------------------------------------
--DATA QUALITY CHECKS
-----------------------------------------------------------
SELECT
        COUNT(*)                                AS total_rows, --(all rows in table)
        COUNT(Distinct Date)                   AS trading_days, --unique dates with sales
        MIN(Date)                               AS start_date,
        MAX(Date)                               AS end_date,
        DATEDIFF(MAX(Date), MIN(Date)) + 1      AS calendar_days --days in the date range
FROM june_intake.retail_sales_casestudy.retail_sales_dataset;

--Step 1: Checking column names and data types
DESCRIBE june_intake.retail_sales_casestudy.retail_sales_dataset;

--Step 2: Count blanks per column(for each row, score 1 if cell is blank and 0 if not, then add up the scores)
SELECT
        SUM(CASE WHEN Date             IS NULL THEN 1 ELSE 0 END) AS blank_dates,
        SUM(CASE WHEN Sales           IS NULL THEN 1 ELSE 0 END) AS blank_sales,
        SUM(CASE WHEN `Cost Of Sales`   IS NULL THEN 1 ELSE 0 END) AS blank_cost,
        SUM(CASE WHEN `Quantity Sold`   IS NULL THEN 1 ELSE 0 END) AS blank_qty
FROM june_intake.retail_sales_casestudy.retail_sales_dataset;

--Step 3: Checking for negative values on Sales, Cost of sales and Qty Sold columns
SELECT *
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
WHERE Sales <0
        OR `Cost Of Sales` <0
        OR `Quantity Sold` <0;

--Step 4: Count loss-making days --607
SELECT COUNT(*) AS loss_days
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
WHERE Sales < `Cost Of Sales`;

--Step 5: Fix date format
SELECT
        CAST(Date AS DATE)                      AS sale_date,      -- 2013-12-30
        YEAR(Date)                              AS year,           -- 2013
        QUARTER(Date)                           AS quarter,        -- 4
        MONTH(Date)                             AS month_num,      -- 12
        DATE_FORMAT(Date, 'MMM')                AS month_name,     -- Dec
        DAY(Date)                               AS day,            -- 30
        DATE_FORMAT(Date, 'EEEE')               AS day_name,       -- Monday
        CASE WHEN DAYOFWEEK(Date) IN (1, 7)     THEN 'Weekend'
                ELSE 'Weekday' END              AS day_type,       -- Weekday
        ROUND(Sales, 2)                         AS sales,
        ROUND(`Cost Of Sales`, 2)               AS cost_of_sales,
        CAST(`Quantity Sold` AS INT)            AS qty_sold
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
WHERE Date              IS NOT NULL
  AND Sales             IS NOT NULL
  AND `Cost Of Sales`   IS NOT NULL
  AND `Quantity Sold`   IS NOT NULL
ORDER BY sale_date;

--Step 6: Calculate price and profit measures for each day
SELECT
    CAST(Date AS DATE)                                              AS sale_date,
    ROUND(Sales, 2)                                                 AS sales,
    ROUND(`Cost Of Sales`, 2)                                       AS cost_of_sales,
    `Quantity Sold`                                                 AS qty_sold,
    ROUND(Sales - `Cost Of Sales`, 2)                               AS gross_profit,
    ROUND(Sales / NULLIF(`Quantity Sold`, 0), 2)                    AS price_per_unit,   -- Q1
    ROUND((Sales - `Cost Of Sales`) / NULLIF(Sales, 0) * 100, 2)    AS gp_pct,           -- Q3 (Gross profit %)
    ROUND((Sales - `Cost Of Sales`) / NULLIF(`Quantity Sold`, 0), 2) AS gp_per_unit,      -- Q4 (Rand)
    ROUND(((Sales / NULLIF(`Quantity Sold`, 0)) - (`Cost Of Sales` / NULLIF(`Quantity Sold`, 0)))
          / NULLIF(Sales / NULLIF(`Quantity Sold`, 0), 0) * 100, 2)   AS gp_pct_per_unit   -- Q4 (%)
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
WHERE Date              IS NOT NULL
  AND Sales             IS NOT NULL
  AND `Cost Of Sales`   IS NOT NULL
  AND `Quantity Sold`   IS NOT NULL
ORDER BY sale_date;

--Step 7: Average unit price
SELECT
    ROUND(SUM(Sales) / SUM(`Quantity Sold`), 2)                AS weighted_avg_price, --average price each unit was actually sold at
    ROUND(AVG(Sales / NULLIF(`Quantity Sold`, 0)), 2)          AS simple_avg_price ---treats all days as equal
FROM june_intake.retail_sales_casestudy.retail_sales_dataset;

--Step 8: Flag promotion Dates
SELECT
    Date,
    Sales,
    `Quantity Sold`,
    ROUND(Sales / NULLIF(`Quantity Sold`, 0), 2)                    AS price_per_unit, --calculates that day's price per unit
    ROUND(MAX(Sales / NULLIF(`Quantity Sold`, 0)) OVER (ORDER BY Date
          ROWS BETWEEN 28 PRECEDING AND 27 FOLLOWING), 2)           AS regular_price, --For each 8wk total, find the highest price in that stretch, call it regular price
    CASE WHEN Sales / NULLIF(`Quantity Sold`, 0)
              <= 0.95 * MAX(Sales / NULLIF(`Quantity Sold`, 0)) OVER (ORDER BY Date
                        ROWS BETWEEN 28 PRECEDING AND 27 FOLLOWING)                    --Check whether day's price is at least 5% below regular price
         THEN 'Promo' ELSE 'Regular' END                            AS price_type      --If yes, label day "Promo", if not label it "Regular"
FROM june_intake.retail_sales_casestudy.retail_sales_dataset
ORDER BY Date;                                                                         --show results from the earliest date to latest

---------------------------------------------------------------------------------------------
---FINAL TABLE
---------------------------------------------------------------------------------------------------
CREATE OR REPLACE TABLE june_intake.retail_sales_casestudy.sales_final AS
WITH clean AS (
    -- Step A: Clean data - fix date format, add date parts, keep complete rows only
    SELECT
        CAST(Date AS DATE)                      AS sale_date,
        YEAR(Date)                              AS year,
        MONTH(Date)                             AS month_num,
        DATE_FORMAT(Date, 'MMM')                AS month_name,
        DATE_FORMAT(Date, 'yyyy-MM')            AS year_month,
        DATE_FORMAT(Date, 'EEEE')               AS day_name,
        CASE WHEN DAYOFWEEK(Date) IN (1, 7) THEN 'Weekend'
             ELSE 'Weekday' END                 AS day_type,
        Sales                                   AS sales,
        `Cost Of Sales`                         AS cost_of_sales,
        CAST(`Quantity Sold` AS INT)            AS quantity_sold
    FROM june_intake.retail_sales_casestudy.retail_sales_dataset
    WHERE Date            IS NOT NULL
      AND Sales           IS NOT NULL
      AND `Cost Of Sales` IS NOT NULL
      AND `Quantity Sold` IS NOT NULL
),
metrics AS (
    -- Step B: Daily price and profit measures (Q1, Q3, Q4)
    SELECT
        *,
        sales - cost_of_sales                                AS gross_profit,
        sales / NULLIF(quantity_sold, 0)                     AS price_per_unit,
        (sales - cost_of_sales) / NULLIF(sales, 0) * 100     AS gp_pct,
        (sales - cost_of_sales) / NULLIF(quantity_sold, 0)   AS gp_per_unit
    FROM clean
),
promo AS (
    -- Step C: Regular price = highest price in surrounding 8 weeks
    SELECT
        *,
        MAX(price_per_unit) OVER (ORDER BY sale_date
            ROWS BETWEEN 28 PRECEDING AND 27 FOLLOWING)      AS regular_price
    FROM metrics
)
-- Step D: Final columns, rounded for presentation, with labels
SELECT
    sale_date, year, month_num, month_name, year_month, day_name, day_type,
    ROUND(sales, 2)                 AS sales,
    ROUND(cost_of_sales, 2)         AS cost_of_sales,
    quantity_sold,
    ROUND(gross_profit, 2)          AS gross_profit,
    ROUND(price_per_unit, 2)        AS price_per_unit,     -- Q1
    ROUND(gp_pct, 2)                AS gp_pct,             -- Q3 (also = Q4 % per unit)
    ROUND(gp_per_unit, 2)           AS gp_per_unit,        -- Q4 (Rand)
    ROUND(regular_price, 2)         AS regular_price,
    CASE WHEN price_per_unit <= 0.95 * regular_price
         THEN 'Promo' ELSE 'Regular' END           AS price_type,   -- Q5
    CASE WHEN gross_profit < 0
         THEN 'Loss day' ELSE 'Profit day' END     AS profit_type   -- Q6
FROM promo;

-- Check: expect 1,053 rows
SELECT * FROM june_intake.retail_sales_casestudy.sales_final ORDER BY sale_date;

-- Step 7 (Q2) now reads from the final table
SELECT
    ROUND(SUM(sales) / SUM(quantity_sold), 2)   AS weighted_avg_price,
    ROUND(AVG(price_per_unit), 2)               AS simple_avg_price
FROM june_intake.retail_sales_casestudy.sales_final;
