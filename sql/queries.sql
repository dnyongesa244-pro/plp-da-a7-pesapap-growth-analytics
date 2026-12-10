-- Validation query: Do the users, experiment, and transaction tables contain the expected row counts?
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

-- Question b: Which counties generate the most revenue, and what are their transaction counts and average order values?
SELECT
    u.county,
    SUM(t.amount) AS revenue,
    COUNT(t.txn_id) AS order_count,
    ROUND(AVG(t.amount), 2) AS aov
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue DESC;

-- Question c: Which products have more than 200 transactions, and what revenue do they generate?
SELECT
    product,
    COUNT(txn_id) AS order_count,
    SUM(amount) AS total_revenue
FROM transactions
GROUP BY product
HAVING COUNT(txn_id) > 200
ORDER BY order_count DESC;

-- Question d: How do counties rank by total transaction revenue?
SELECT
    u.county,
    SUM(t.amount) AS revenue,
    COUNT(t.txn_id) AS order_count,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS revenue_rank
FROM transactions AS t
JOIN users AS u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY revenue_rank, revenue DESC;

-- Question e: How many transactions and how much revenue fall into each order-size tier?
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

-- Question f: What are the total revenue, transaction count, and average order value for the data period?
SELECT
    MIN(txn_date) AS period_start,
    MAX(txn_date) AS period_end,
    SUM(amount) AS total_revenue,
    COUNT(txn_id) AS total_transactions,
    ROUND(AVG(amount), 2) AS aov
FROM transactions;

-- Question g: How does total monthly revenue change month over month, in amount, percentage, and status?
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', txn_date) AS month,
        SUM(amount) AS revenue
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
),
monthly_changes AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_revenue
)
SELECT
    month,
    revenue,
    previous_revenue,
    revenue - previous_revenue AS mom_change,
    ROUND(100.0 * (revenue - previous_revenue) / NULLIF(previous_revenue, 0), 2) AS mom_growth_pct,
    CASE
        WHEN previous_revenue IS NULL THEN 'Baseline'
        WHEN revenue > previous_revenue THEN 'Growth'
        WHEN revenue < previous_revenue THEN 'Decline'
        ELSE 'Flat'
    END AS mom_status
FROM monthly_changes
ORDER BY month;

-- Question h: How does monthly transaction revenue change month over month for each acquisition channel?
WITH channel_monthly_revenue AS (
    SELECT
        u.acquisition_channel,
        strftime('%Y-%m', t.txn_date) AS month,
        SUM(t.amount) AS revenue
    FROM transactions AS t
    JOIN users AS u ON u.user_id = t.user_id
    GROUP BY u.acquisition_channel, strftime('%Y-%m', t.txn_date)
),
channel_monthly_changes AS (
    SELECT
        acquisition_channel,
        month,
        revenue,
        LAG(revenue) OVER (
            PARTITION BY acquisition_channel
            ORDER BY month
        ) AS previous_revenue
    FROM channel_monthly_revenue
)
SELECT
    acquisition_channel,
    month,
    revenue,
    previous_revenue,
    revenue - previous_revenue AS mom_change,
    ROUND(100.0 * (revenue - previous_revenue) / NULLIF(previous_revenue, 0), 2) AS mom_growth_pct,
    CASE
        WHEN previous_revenue IS NULL THEN 'Baseline'
        WHEN revenue > previous_revenue THEN 'Growth'
        WHEN revenue < previous_revenue THEN 'Decline'
        ELSE 'Flat'
    END AS mom_status
FROM channel_monthly_changes
ORDER BY acquisition_channel, month;
