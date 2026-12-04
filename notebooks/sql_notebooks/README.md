# Customer Churn Project - Phase 1: Database Management & SQL

Dataset: Telco Customer Churn (7,043 customers, 21 original columns)
Database: SQLite (`telco_churn.db`)

## Folder contents

| File | Purpose |
|---|---|
| `01_schema.ipynb` | Creates the 4 relational tables (keys, constraints, index) and verifies them |
| `02_load_data.ipynb` | Loads `Telco-Customer-Churn.csv` into the tables and checks row counts |
| `03_unified_query.ipynb` | Joins the 4 tables into one unified table and exports `unified_customers.csv` |
| `04_analysis_queries.ipynb` | 5 exploratory SQL queries (JOIN, GROUP BY, HAVING, CTE, window function) |
| `Telco-Customer-Churn.csv` | Original raw dataset (unchanged) |
| `telco_churn.db` | Ready-made SQLite database |
| `unified_customers.csv` | **Output of this phase - input for the next phase** |
| `screenshots/` | ER diagram and earlier previews |

All notebooks are already executed, so the results are visible under each cell without running anything.

## How to run (VS Code)

1. Install the **Jupyter** extension.
2. `pip install -r requirements.txt`
3. Open a notebook, select your Python kernel (top right), then **Run All**.
4. Run them in order: 01 -> 02 -> 03 -> 04. Keep all files in the same folder (the notebooks use relative paths).

SQL cells start with `%%sql`. Results appear as formatted tables under the cell.

## Database design

- `customers` (customer_id PK, gender, senior_citizen, partner, dependents, tenure_months)
- `subscriptions` (subscription_id PK, customer_id FK, phone_service, multiple_lines, internet_service, online_security, online_backup, device_protection, streaming_tv, streaming_movies, contract_type, churn)
- `transactions` (transaction_id PK, customer_id FK, payment_method, paperless_billing, monthly_charges, total_charges)
- `support` (support_id PK, customer_id FK, tech_support)

All tables are linked through `customer_id`. Each table has 7,043 rows.

The original dataset is one flat file with no monthly transaction history and no support tickets, so `transactions` is one billing-summary row per customer and `support` is the tech-support plan status per customer. No data was invented.

## Unified table (`unified_customers.csv`)

7,043 rows x 25 columns, one row per customer. Target: `churn` (1 = left, 0 = stayed), overall rate 26.54%.

Derived columns: `tenure_group`, `num_addon_services`, `avg_monthly_spend`, `auto_pay`.

## Notes for the next phase (cleaning / modelling)

1. `total_charges` and `avg_monthly_spend` are NULL for 11 new customers (tenure_months = 0). Decide how to handle them (fill with 0 or drop).
2. Categorical columns are still TEXT and need encoding before modelling.
3. `tenure_group` is derived from `tenure_months`, and `avg_monthly_spend` from `total_charges` and `tenure_months`. Consider this redundancy before using them together.
4. Some columns have a third value instead of Yes/No: `No phone service` and `No internet service`. `num_addon_services` counts only `Yes`.
5. Classes are imbalanced (about 73% stayed / 27% churned).

## Key findings

- Churn by contract: Month-to-month 42.7% | One year 11.3% | Two year 2.8%
- Highest-risk segment: Electronic check + Fiber optic = 53.2% churn (1,595 customers)
- Tech support (internet customers only): 41.6% churn without it vs 15.2% with it
