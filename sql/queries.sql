[54]
0s



[55]
0s



[56]
0s
with open("sql/queries.sql", "r") as file:
    print(file.read())

-- VALIDATION: How many transactions occurred before user signup?
SELECT COUNT(*) AS invalid_transactions
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) < DATE(u.signup_date);


-- QUESTION A: How many users are registered in each county?
SELECT county, COUNT(*) AS total_users
FROM users
GROUP BY county
ORDER BY total_users DESC;


-- QUESTION B: Which acquisition channels bring in the most users?
SELECT acquisition_channel,
       COUNT(*) AS total_signups
FROM users
GROUP BY acquisition_channel
ORDER BY total_signups DESC;


-- QUESTION C: What is the transaction volume and revenue by product?
SELECT product,
       COUNT(*) AS transaction_count,
       SUM(amount) AS total_revenue,
       ROUND(AVG(amount), 2) AS average_transaction_value
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY product
ORDER BY total_revenue DESC;


-- QUESTION D: Which counties generate the most transaction revenue?
SELECT u.county,
       COUNT(t.txn_id) AS transaction_count,
       SUM(t.amount) AS total_revenue
FROM users u
JOIN transactions t ON u.user_id = t.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.county
ORDER BY total_revenue DESC;


-- QUESTION E: Who are the ten highest-value users by total spending?
SELECT u.user_id,
       u.county,
       u.acquisition_channel,
       COUNT(t.txn_id) AS transaction_count,
       SUM(t.amount) AS total_spending
FROM users u
JOIN transactions t ON u.user_id = t.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY u.user_id, u.county, u.acquisition_channel
ORDER BY total_spending DESC
LIMIT 10;


-- QUESTION F: What is the average transaction value for each product?
SELECT product,
       ROUND(AVG(amount), 2) AS average_transaction_value,
       COUNT(*) AS transaction_count
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE DATE(t.txn_date) >= DATE(u.signup_date)
GROUP BY product
ORDER BY average_transaction_value DESC;


-- QUESTION G: How does monthly revenue change compared with the previous month?
-- Uses a CTE, CASE WHEN and LAG.
WITH monthly_revenue AS (
    SELECT strftime('%Y-%m', t.txn_date) AS month,
           SUM(t.amount) AS revenue
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY strftime('%Y-%m', t.txn_date)
),
revenue_comparison AS (
    SELECT month,
           revenue,
           LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_revenue
)
SELECT month,
       revenue,
       previous_revenue,
       ROUND(revenue - previous_revenue, 2) AS revenue_change,
       CASE
           WHEN previous_revenue IS NULL THEN 'No previous month'
           WHEN revenue > previous_revenue THEN 'Growth'
           WHEN revenue < previous_revenue THEN 'Decline'
           ELSE 'No change'
       END AS growth_status
FROM revenue_comparison
ORDER BY month;


-- QUESTION H: How does monthly active-user growth compare with the previous month?
-- Uses a CTE, CASE WHEN and LAG.
WITH monthly_active_users AS (
    SELECT strftime('%Y-%m', t.txn_date) AS month,
           COUNT(DISTINCT t.user_id) AS active_users
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE DATE(t.txn_date) >= DATE(u.signup_date)
    GROUP BY strftime('%Y-%m', t.txn_date)
),
active_user_comparison AS (
    SELECT month,
           active_users,
           LAG(active_users) OVER (ORDER BY month) AS previous_active_users
    FROM monthly_active_users
)
SELECT month,
       active_users,
       previous_active_users,
       active_users - previous_active_users AS user_change,
       CASE
           WHEN previous_active_users IS NULL THEN 'No previous month'
           WHEN active_users > previous_active_users THEN 'Growth'
           WHEN active_users < previous_active_users THEN 'Decline'
           ELSE 'No change'
       END AS growth_status
FROM active_user_comparison
ORDER BY month;
