
-- PESAPAP GROWTH ANALYTICS
-- SQL BUSINESS QUESTIONS

-- DATA VALIDATION
-- Check the number of transactions occurring before users registered.

SELECT
    COUNT(*) AS invalid_transactions,
    COUNT(DISTINCT t.user_id) AS affected_users
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) < DATE(u.signup_date);


-- Create a view containing only transactions occurring
-- on or after the user's signup date.

CREATE VIEW IF NOT EXISTS valid_transactions AS
SELECT t.*
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date);


-- QUESTION A
-- Confirm that the users, transactions and experiment
-- tables have been loaded into the SQLite database.
-- Actual pandas to_sql loading is performed in the notebook.

SELECT name AS table_name
FROM sqlite_master
WHERE type = 'table'
  AND name IN ('users', 'transactions', 'experiment')
ORDER BY name;


-- QUESTION B
-- Return the ten largest transactions by transaction amount.

SELECT
    txn_id,
    user_id,
    product,
    amount,
    txn_date
FROM valid_transactions
ORDER BY amount DESC
LIMIT 10;


-- QUESTION C
-- Return total revenue, transaction count and average
-- transaction value per county, sorted by revenue.

SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS total_revenue,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM valid_transactions t
JOIN users u
    ON t.user_id = u.user_id
GROUP BY u.county
ORDER BY total_revenue DESC;


-- QUESTION D
-- Return products with more than 200 valid transactions.

SELECT
    product,
    COUNT(txn_id) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_revenue
FROM valid_transactions
GROUP BY product
HAVING COUNT(txn_id) > 200
ORDER BY transaction_count DESC;


-- QUESTION E
-- Rank counties by valid transaction revenue using RANK().

WITH county_revenue AS (
    SELECT
        u.county,
        SUM(t.amount) AS total_revenue
    FROM valid_transactions t
    JOIN users u
        ON t.user_id = u.user_id
    GROUP BY u.county
)

SELECT
    county,
    ROUND(total_revenue, 2) AS total_revenue,
    RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank
FROM county_revenue
ORDER BY revenue_rank;


-- QUESTION F
-- Classify transactions as Large, Medium or Small
-- and count transactions in each category.
-- Large: amount >= 5000
-- Medium: amount >= 1000 and < 5000
-- Small: amount < 1000

SELECT
    CASE
        WHEN amount >= 5000 THEN 'Large'
        WHEN amount >= 1000 THEN 'Medium'
        ELSE 'Small'
    END AS transaction_size,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_revenue
FROM valid_transactions
GROUP BY transaction_size
ORDER BY
    CASE transaction_size
        WHEN 'Large' THEN 1
        WHEN 'Medium' THEN 2
        ELSE 3
    END;


-- QUESTION G
-- Calculate monthly revenue using a CTE,
-- compare it with the previous month using LAG(),
-- and classify the month-on-month revenue movement.

WITH monthly_revenue AS (
    SELECT
        STRFTIME('%Y-%m', txn_date) AS month,
        SUM(amount) AS revenue
    FROM valid_transactions
    GROUP BY STRFTIME('%Y-%m', txn_date)
),

revenue_comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY month
        ) AS previous_month_revenue
    FROM monthly_revenue
)

SELECT
    month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(revenue - previous_month_revenue, 2) AS revenue_change,
    CASE
        WHEN previous_month_revenue IS NULL THEN 'First Month'
        WHEN revenue > previous_month_revenue THEN 'Increased'
        WHEN revenue < previous_month_revenue THEN 'Decreased'
        ELSE 'Unchanged'
    END AS revenue_trend
FROM revenue_comparison
ORDER BY month;


-- QUESTION H
-- Cross-check monthly revenue in SQL against pandas.
-- Use a CTE, LAG() and CASE WHEN to calculate
-- monthly revenue changes and classify the trend.

WITH monthly_summary AS (
    SELECT
        STRFTIME('%Y-%m', txn_date) AS month,
        COUNT(txn_id) AS transaction_count,
        SUM(amount) AS monthly_revenue
    FROM valid_transactions
    GROUP BY STRFTIME('%Y-%m', txn_date)
),

monthly_comparison AS (
    SELECT
        month,
        transaction_count,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY month
        ) AS previous_month_revenue
    FROM monthly_summary
)

SELECT
    month,
    transaction_count,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    CASE
        WHEN previous_month_revenue IS NULL THEN 'First Month'
        WHEN monthly_revenue > previous_month_revenue THEN 'Increased'
        WHEN monthly_revenue < previous_month_revenue THEN 'Decreased'
        ELSE 'Unchanged'
    END AS revenue_trend
FROM monthly_comparison
ORDER BY month;
