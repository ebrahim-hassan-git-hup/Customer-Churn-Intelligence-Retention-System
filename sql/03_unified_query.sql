-- # 03 - Unified Customer Table
-- Joins the 4 tables into **one row per customer** and adds engineered features.
-- The result is exported to `unified_customers.csv`, which is the input of the next phase.
--
-- **Derived columns**
-- - `tenure_group`: `0-12`, `13-24`, `25-48`, `49-72` (months)
-- - `num_addon_services`: count of `Yes` among online_security, online_backup, device_protection, tech_support, streaming_tv, streaming_movies
-- - `avg_monthly_spend`: total_charges / tenure_months
-- - `auto_pay`: 1 if the payment method is automatic
-- - `churn`: target variable (1 = left, 0 = stayed)

SELECT
    c.customer_id,
    -- demographics
    c.gender, c.senior_citizen, c.partner, c.dependents, c.tenure_months,
    CASE
        WHEN c.tenure_months <= 12 THEN '0-12'
        WHEN c.tenure_months <= 24 THEN '13-24'
        WHEN c.tenure_months <= 48 THEN '25-48'
        ELSE '49-72'
    END AS tenure_group,

    -- subscription
    s.phone_service, s.multiple_lines, s.internet_service,
    s.online_security, s.online_backup, s.device_protection,
    s.streaming_tv, s.streaming_movies, s.contract_type,

    -- support
    sp.tech_support,

    -- transactions
    t.payment_method, t.paperless_billing,
    t.monthly_charges, t.total_charges,

    -- derived behavioural features
    (s.online_security   = 'Yes') + (s.online_backup     = 'Yes') +
    (s.device_protection = 'Yes') + (sp.tech_support     = 'Yes') +
    (s.streaming_tv      = 'Yes') + (s.streaming_movies  = 'Yes')
        AS num_addon_services,
    ROUND(t.total_charges / NULLIF(c.tenure_months, 0), 2) AS avg_monthly_spend,
    CASE WHEN t.payment_method LIKE '%automatic%' THEN 1 ELSE 0 END AS auto_pay,

    -- target variable
    CASE s.churn WHEN 'Yes' THEN 1 ELSE 0 END AS churn
FROM customers     c
JOIN subscriptions s  ON s.customer_id  = c.customer_id
LEFT JOIN support  sp ON sp.customer_id = c.customer_id
LEFT JOIN transactions t ON t.customer_id = c.customer_id
ORDER BY c.customer_id;

-- ## Preview (first 10 rows)

-- ## Export to CSV

-- ## Sanity checks
