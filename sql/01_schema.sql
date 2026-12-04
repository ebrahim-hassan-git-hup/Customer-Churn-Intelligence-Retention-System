-- Active: 1793644559154@@127.0.0.1@3306
-- # 01 - Database Schema
-- **Customer Churn Project - Phase 1: Database Management & SQL**
--
-- Creates the 4 relational tables in SQLite (`telco_churn.db`). All tables are linked through `customer_id`.
--
-- Run order: `01_schema` -> `02_load_data` -> `03_unified_query` -> `04_analysis_queries`
--
-- ![ER diagram](screenshots/01_er_diagram.png)

-- Active: 1793644559154@@127.0.0.1@3306
-- ## Reset: enable foreign keys and drop old tables

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS support;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS subscriptions;
DROP TABLE IF EXISTS customers;

-- ## 1) customers - demographics

CREATE TABLE customers (
    customer_id     TEXT PRIMARY KEY,
    gender          TEXT CHECK (gender IN ('Male','Female')),
    senior_citizen  INTEGER CHECK (senior_citizen IN (0,1)),
    partner         TEXT CHECK (partner IN ('Yes','No')),
    dependents      TEXT CHECK (dependents IN ('Yes','No')),
    tenure_months   INTEGER NOT NULL CHECK (tenure_months >= 0)
);

-- ## 2) subscriptions - services, contract and churn status (target variable)

CREATE TABLE subscriptions (
    subscription_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id       TEXT NOT NULL UNIQUE REFERENCES customers(customer_id),
    phone_service     TEXT,
    multiple_lines    TEXT,
    internet_service  TEXT,
    online_security   TEXT,
    online_backup     TEXT,
    device_protection TEXT,
    streaming_tv      TEXT,
    streaming_movies  TEXT,
    contract_type     TEXT,
    churn             TEXT CHECK (churn IN ('Yes','No'))
);

-- ## 3) transactions - billing and payment method

CREATE TABLE transactions (
    transaction_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id       TEXT NOT NULL REFERENCES customers(customer_id),
    payment_method    TEXT,
    paperless_billing TEXT,
    monthly_charges   REAL,
    total_charges     REAL  -- NULL for new customers (tenure = 0)
);

-- ## 4) support - tech support status

CREATE TABLE support (
    support_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id   TEXT NOT NULL UNIQUE REFERENCES customers(customer_id),
    tech_support  TEXT
);

-- ## Index

CREATE INDEX idx_tx_customer ON transactions(customer_id);

-- ## Verify: tables and columns

SELECT m.name AS table_name, p.cid, p.name AS column_name, p.type, p."notnull", p.pk
FROM sqlite_master m, pragma_table_info(m.name) p
WHERE m.type = 'table' AND m.name NOT LIKE 'sqlite_%'
ORDER BY m.name, p.cid;

-- ## Verify: foreign keys

SELECT m.name AS table_name, f."from" AS column_name,
       f."table" AS references_table, f."to" AS references_column
FROM sqlite_master m, pragma_foreign_key_list(m.name) f
WHERE m.type = 'table'
ORDER BY m.name;
