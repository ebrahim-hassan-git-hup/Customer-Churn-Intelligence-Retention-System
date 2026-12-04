-- # 04 - Exploratory SQL Analysis
-- Five exploratory queries using JOIN, GROUP BY, HAVING, CTE and a window function.

-- ## 1) Churn rate by contract type

SELECT s.contract_type,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(s.churn = 'Yes') / COUNT(*), 1) AS churn_pct,
       ROUND(AVG(t.monthly_charges), 2) AS avg_monthly
FROM subscriptions s JOIN transactions t USING (customer_id)
GROUP BY s.contract_type
ORDER BY churn_pct DESC;

-- ## 2) Churn by payment method and internet service (segments with at least 50 customers)

SELECT t.payment_method, s.internet_service,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(s.churn = 'Yes') / COUNT(*), 1) AS churn_pct
FROM transactions t JOIN subscriptions s USING (customer_id)
GROUP BY t.payment_method, s.internet_service
HAVING COUNT(*) >= 50
ORDER BY churn_pct DESC;

-- ## 3) Effect of tech support (internet customers only)

SELECT sp.tech_support,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(s.churn = 'Yes') / COUNT(*), 1) AS churn_pct
FROM support sp JOIN subscriptions s USING (customer_id)
WHERE s.internet_service <> 'No'
GROUP BY sp.tech_support;

-- ## 4) Top 5 customers by total charges within each contract type (window function)

WITH ranked AS (
    SELECT c.customer_id, s.contract_type, t.total_charges, s.churn,
           RANK() OVER (PARTITION BY s.contract_type
                        ORDER BY t.total_charges DESC) AS rnk
    FROM customers c
    JOIN subscriptions s USING (customer_id)
    JOIN transactions  t USING (customer_id)
)
SELECT * FROM ranked WHERE rnk <= 5 ORDER BY contract_type, rnk;

-- ## 5) At-risk customers
-- Month-to-month contract, no tech support, Electronic check, and have not churned yet.

SELECT c.customer_id, c.tenure_months, t.monthly_charges
FROM customers c
JOIN subscriptions s  USING (customer_id)
JOIN support sp       USING (customer_id)
JOIN transactions t   USING (customer_id)
WHERE s.contract_type = 'Month-to-month'
  AND sp.tech_support = 'No'
  AND t.payment_method = 'Electronic check'
  AND s.churn = 'No'
ORDER BY t.monthly_charges DESC
LIMIT 20;
