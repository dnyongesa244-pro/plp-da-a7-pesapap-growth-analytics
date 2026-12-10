-- Validation Query: Check row counts across users, experiment, and transactions tables.
SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL
SELECT 'experiment', COUNT(*) FROM experiment
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions;



-- Question : How many transactions occur before the user's signup_date, and how much revenue do they represent?
SELECT
    COUNT(*) AS pre_signup_txns,
    COUNT(DISTINCT t.user_id) AS affected_users,
    COALESCE(SUM(t.amount), 0) AS pre_signup_revenue,
    MIN(t.txn_date) AS earliest_txn_date,
    MAX(u.signup_date) AS latest_signup_date
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) < date(u.signup_date);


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

-- Question : How do experiment groups A and B compare in user count, conversions, conversion rate, and lift over group A?
SELECT
    "group" AS experiment_group,
    COUNT(user_id) AS users_count,
    SUM(converted) AS conversions,
    ROUND(100.0 * AVG(converted), 2) AS conversion_rate_pct,
    ROUND(
        100.0 * (AVG(converted) - FIRST_VALUE(AVG(converted)) OVER (ORDER BY "group")),
        2
    ) AS lift_vs_a_pp
FROM experiment
GROUP BY "group"
ORDER BY "group";


-- Question : Calculate conversion rates for Group A (312/2800) and Group B (368/2750) and the relative lift of B over A.
WITH counts AS (
    SELECT 'A' AS experiment_group, 2800 AS users_count, 312 AS conversions
    UNION ALL
    SELECT 'B' AS experiment_group, 2750 AS users_count, 368 AS conversions
)
SELECT
    experiment_group,
    users_count,
    conversions,
    ROUND(100.0 * conversions / users_count, 2) AS conversion_rate_pct,
    ROUND(
        100.0 * ((1.0 * conversions / users_count) - FIRST_VALUE(1.0 * conversions / users_count) OVER (ORDER BY experiment_group))
        / FIRST_VALUE(1.0 * conversions / users_count) OVER (ORDER BY experiment_group),
        2
    ) AS relative_lift_pct
FROM counts
ORDER BY experiment_group;



-- Question : How do experiment groups A and B compare in converted vs. non-converted user counts?
SELECT
    "group" AS experiment_group,
    SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) AS converted_users,
    SUM(CASE WHEN converted = 0 THEN 1 ELSE 0 END) AS non_converted_users
FROM experiment
GROUP BY "group"
ORDER BY "group";


-- Question : How many users are in each acquisition channel segment, and what is each segment's share of total transaction value?
SELECT
    u.acquisition_channel AS segment,
    COUNT(DISTINCT u.user_id) AS users_count,
    COALESCE(SUM(t.amount), 0) AS total_transaction_value,
    ROUND(
        100.0 * COALESCE(SUM(t.amount), 0)
        / NULLIF(SUM(COALESCE(SUM(t.amount), 0)) OVER (), 0),
        2
    ) AS value_share_pct
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_transaction_value DESC;


-- Question : How many active users are retained in each signup cohort across months since signup?
WITH cohorts AS (
    SELECT
        user_id,
        strftime('%Y-%m', signup_date) AS cohort_month
    FROM users
),
activity AS (
    SELECT DISTINCT
        t.user_id,
        strftime('%Y-%m', t.txn_date) AS activity_month
    FROM transactions t
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        a.activity_month,
        (
            (CAST(substr(a.activity_month, 1, 4) AS INTEGER) - CAST(substr(c.cohort_month, 1, 4) AS INTEGER)) * 12
            + (CAST(substr(a.activity_month, 6, 2) AS INTEGER) - CAST(substr(c.cohort_month, 6, 2) AS INTEGER))
        ) AS cohort_index,
        COUNT(DISTINCT a.user_id) AS active_users
    FROM cohorts c
    JOIN activity a
        ON c.user_id = a.user_id
    WHERE a.activity_month >= c.cohort_month
    GROUP BY
        c.cohort_month,
        a.activity_month,
        cohort_index
)
SELECT
    cohort_month,
    activity_month,
    cohort_index,
    active_users
FROM cohort_activity
ORDER BY cohort_month, cohort_index;