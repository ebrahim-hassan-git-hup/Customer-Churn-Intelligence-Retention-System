-- Active: 1793644559154@@127.0.0.1@3306
-- # 02 - Load Data
-- Loads the raw CSV (`Telco-Customer-Churn.csv`) into the 4 tables created in `01_schema`.
--
-- The original dataset is one flat file, so every table is derived from its columns. No data is invented:
-- - `transactions` = one billing-summary row per customer
-- - `support` = tech-support plan status per customer
--
-- Safe to re-run: existing rows are deleted before loading.

-- ## Verify: row count per table

SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL SELECT 'transactions',  COUNT(*) FROM transactions
UNION ALL SELECT 'support',       COUNT(*) FROM support;

-- ## Preview each table

SELECT * FROM customers LIMIT 5;

SELECT * FROM subscriptions LIMIT 5;

SELECT * FROM transactions LIMIT 5;

SELECT * FROM support LIMIT 5;
