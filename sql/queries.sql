-- Validation Query: Check row counts across users, experiment, and transactions tables.
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'experiment', COUNT(*) FROM experiment
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;


-- Question a: Which ten individual transactions have the highest transaction amount?
SELECT
   txn_id,
   user_id,
   txn_date,
   product,
   amount
FROM transactions
ORDER BY amount DESC, txn_id ASC
LIMIT 10;

-- Question: Which counties generate the highest transaction revenue, and what are their transaction counts and average transaction values?
SELECT
    u.county,
    SUM(t.amount) AS revenue,
    COUNT(t.txn_id) AS order_count,
    ROUND(AVG(t.amount), 2) AS aov
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.county
ORDER BY revenue DESC;

-- Question: Which products have more than 200 transactions, and what are their transaction counts and total transaction amounts?
SELECT
    product,
    COUNT(txn_id) AS order_count,
    SUM(amount) AS total_revenue
FROM transactions
GROUP BY product
HAVING COUNT(txn_id) > 200
ORDER BY order_count DESC;


-- Question: How do counties rank by total transaction revenue from highest to lowest?
SELECT
    u.county,
    SUM(t.amount) AS revenue,
    COUNT(t.txn_id) AS order_count,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS revenue_rank
FROM transactions t
JOIN users u ON t.user_id = u.user_id
GROUP BY u.county
ORDER BY revenue_rank ASC, revenue DESC;


-- Question: How are transactions distributed across Large, Medium, and Small size tiers, and how many transactions and how much revenue fall into each tier and percentag share accros each tire?
WITH bucketed AS (
    SELECT
        txn_id,
        amount,
        CASE
            WHEN amount >= 5000 THEN 'Large'
            WHEN amount >= 1000 THEN 'Medium'
            ELSE 'Small'
        END AS order_size
    FROM transactions
)
SELECT
    order_size,
    COUNT(txn_id) AS order_count,
    SUM(amount) AS total_revenue,
    ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS pct_revenue
FROM bucketed
GROUP BY order_size
ORDER BY total_revenue DESC;


-- Question : How does monthly revenue change month-over-month, and how does each month classify by growth tier?
WITH monthly_rev AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        SUM(amount) AS monthly_revenue
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
),
with_lag AS (
    SELECT
        month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY month) AS prev_month_revenue,
        monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month) AS mom_change
    FROM monthly_rev
)
SELECT
    month,
    monthly_revenue,
    prev_month_revenue,
    mom_change,
    CASE
        WHEN prev_month_revenue IS NULL THEN 'Baseline'
        WHEN mom_change > 0 THEN 'Growth'
        WHEN mom_change < 0 THEN 'Decline'
        ELSE 'Flat'
    END AS mom_status
FROM with_lag
ORDER BY month;

-- Question : What are the total revenue, total transactions ,  and average order value (AOV) for the half year?
SELECT
    MIN(txn_date) AS period_start,
    MAX(txn_date) AS period_end,
    SUM(amount) AS total_revenue,
    COUNT(txn_id) AS total_transactions,
    ROUND(AVG(amount), 2) AS aov
FROM transactions;


-- Question : How does monthly revenue change month-over-month, including month-over-month growth and status classification?
WITH monthly_rev AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        SUM(amount) AS monthly_revenue
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
),
with_lag AS (
    SELECT
        month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (ORDER BY month) AS prev_month_revenue,
        monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month) AS mom_change,
        ROUND(
            100.0 * (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY month))
            / NULLIF(LAG(monthly_revenue) OVER (ORDER BY month), 0),
            2
        ) AS mom_growth_pct
    FROM monthly_rev
)
SELECT
    month,
    monthly_revenue,
    prev_month_revenue,
    mom_change,
    mom_growth_pct,
    CASE
        WHEN prev_month_revenue IS NULL THEN 'Baseline'
        WHEN mom_change > 0 THEN 'Growth'
        WHEN mom_change < 0 THEN 'Decline'
        ELSE 'Flat'
    END AS mom_status
FROM with_lag
ORDER BY month;

-- Question : What is the share of orders and revenue by acquisition channel, and what is the average order value (AOV) by channel?
SELECT
    u.acquisition_channel,
    COUNT(t.txn_id) AS total_orders,
    ROUND(100.0 * COUNT(t.txn_id) / NULLIF(SUM(COUNT(t.txn_id)) OVER (), 0), 2) AS order_share_pct,
    COALESCE(SUM(t.amount), 0) AS total_revenue,
    ROUND(100.0 * COALESCE(SUM(t.amount), 0) / NULLIF(SUM(COALESCE(SUM(t.amount), 0)) OVER (), 0), 2) AS revenue_share_pct,
    ROUND(AVG(t.amount), 2) AS aov
FROM users u
LEFT JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_revenue DESC;