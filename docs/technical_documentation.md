# Technical Documentation — Customer Churn Intelligence & Retention System

## 1. System Architecture Overview

The **Customer Churn Intelligence & Retention System** follows a modular four-tier analytical architecture designed for end-to-end data ingestion, relational modeling, machine learning inference, and interactive visualization:

```
┌─────────────────────────────────────────────────────────────────────────┐
│ 1. Data Ingestion & Relational Storage Layer (SQLite: telco_churn.db)   │
│    • Normalized Tables: customers, subscriptions, transactions, support │
│    • Analytical Query / View: Unified customer features & predictions   │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ SQL Queries (sqlite3)
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 2. Data Processing & ML Pipeline (Python, Pandas, Scikit-Learn, SMOTE)  │
│    • Cleaning, encoding, scaling, & behavioral feature engineering      │
│    • Model comparison (LR, KNN, DT, SVM) -> Selected: Logistic Reg.     │
│    • Serialized Artifacts: churn_model.joblib & model_metadata.json     │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ Live DB Polling & Normalization
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 3. Application Backend & Normalization Layer (dashboard.ipynb)          │
│    • _resolve_db_path(), _fetch_raw_from_db(), load_data()              │
│    • Schema mapping, risk tiering, tenure grouping, compute_dashboard() │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ Reactive Callbacks & dcc.Interval
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ 4. Presentation & Interactive UI Layer (Plotly / Dash)                  │
│    • Multi-select filters, KPI cards, Plotly charts, DataTable + CSV    │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Database Schema & Data Modeling

### 2.1 Relational Schema (`telco_churn.db`)
The SQLite database enforces referential integrity (`PRAGMA foreign_keys = ON`) across four normalized tables linked via `customer_id`:

| Table Name | Primary Key | Foreign Keys | Attributes & Constraints |
| :--- | :--- | :--- | :--- |
| **`customers`** | `customer_id` (`TEXT`) | — | `gender` (`Male`/`Female`), `senior_citizen` (`0`/`1`), `partner` (`Yes`/`No`), `dependents` (`Yes`/`No`), `tenure_months` (`INTEGER >= 0`) |
| **`subscriptions`** | `subscription_id` (`INTEGER`) | `customer_id` (`UNIQUE` -> `customers`) | `phone_service`, `multiple_lines`, `internet_service`, `online_security`, `online_backup`, `device_protection`, `streaming_tv`, `streaming_movies`, `contract_type`, `churn` (`Yes`/`No`) |
| **`transactions`** | `transaction_id` (`INTEGER`) | `customer_id` -> `customers` (Indexed via `idx_tx_customer`) | `payment_method`, `paperless_billing`, `monthly_charges` (`REAL`), `total_charges` (`REAL`) |
| **`support`** | `support_id` (`INTEGER`) | `customer_id` (`UNIQUE` -> `customers`) | `tech_support` (`TEXT`) |

### 2.2 SQL Execution Pipeline
1. **`01_schema.sql`**: Creates the 4 relational tables, primary/foreign key constraints, and index `idx_tx_customer`.
2. **`02_load_data.sql`**: Populates the tables from raw `Telco-Customer-Churn.csv` and validates row counts.
3. **`03_unified_query.sql`**: Joins all 4 tables into one customer-level record and engineers derived features:
   - `tenure_group`: Categorized into `0-12`, `13-24`, `25-48`, and `49-72` months.
   - `num_addon_services`: Sum of active add-on subscriptions (`0` to `6`).
   - `avg_monthly_spend`: `ROUND(total_charges / NULLIF(tenure_months, 0), 2)`.
   - `auto_pay`: Binary flag (`1` if `payment_method` contains `'automatic'`, else `0`).
   - `churn`: Binary target (`1` for `'Yes'`, `0` for `'No'`).
4. **`04_analysis_queries.sql`**: Executes exploratory SQL queries using `JOIN`, `GROUP BY`, `HAVING`, CTEs (`WITH`), and window functions (`RANK() OVER`).

---

## 3. Machine Learning & Modeling Specifications

### 3.1 Preprocessing & Imbalance Strategy
- **Data Splitting & Leakage Prevention:** Hyperparameter tuning (`GridSearchCV` optimizing `roc_auc`) is performed on the original training split (`X_train, y_train`) before applying **SMOTE** oversampling (`X_train_sm, y_train_sm`) strictly on training data.
- **Evaluation Metrics:** Models are evaluated on the held-out test set ($1,409$ records) using **ROC-AUC**, **Recall**, **F1-Score**, **Precision**, and **Accuracy**.

### 3.2 Model Comparison Results
| Model | ROC-AUC (Test) | Recall | Precision | F1-Score | Accuracy | Selection Status |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Logistic Regression** | **0.843** | 0.789 | 0.512 | 0.621 | 0.744 | **Selected Production Model** |
| **SVM (`C=0.01`)** | 0.831 | 0.773 | 0.522 | **0.623** | 0.752 | Rejected (slower, lower ROC-AUC, boundary `C`) |
| **Decision Tree (`max_depth=5`)** | 0.823 | 0.733 | **0.536** | 0.619 | **0.761** | Rejected (lowest ROC-AUC and Recall) |
| **KNN** | 0.828 | **0.850** | 0.470 | 0.606 | 0.706 | Rejected (lowest Precision & Accuracy) |

### 3.3 Model Artifacts
- **`models/churn_model.joblib`**: Serialized `LogisticRegression` estimator verified via reload sanity checks.
- **`models/model_metadata.json`**: Stores model name, decision threshold (`0.5`), ordered feature list, test metrics, training shape, and `random_state` (`42`).

---

## 4. Dashboard Architecture & Dynamic Data Layer

### 4.1 Database Connection & Schema Normalization (`dashboard.ipynb`)
Instead of relying on a static CSV file, the dashboard queries SQLite dynamically:
- **`_resolve_db_path(db_path)`**: Locates `telco_churn.db` across configured candidate paths.
- **`_fetch_raw_from_db(db_path)`**: Inspects `sqlite_master` and prioritizes reading from `customer_churn_predictions` (if available) or dynamically joins `customers`, `subscriptions`, `transactions`, and `support`.
- **`load_data(db_path)`**: Normalizes column names (`customer_id`, `churn`, `churn_probability`, `monthly_charges`, `tenure_months`, `contract_type`), derives `tenure_group`, classifies `customer_segment` (`Senior`, `Family`, `Single adult`), and assigns `risk_tier`:
  - `High Risk`: `churn_probability >= 0.70`
  - `Medium Risk`: `0.40 <= churn_probability < 0.70`
  - `Low Risk`: `churn_probability < 0.40`

### 4.2 Reactive Callbacks & State Management
- **`compute_dashboard(df, segments, contracts, risks)`**: Computes filtered KPIs (`Total Customers`, `Actual Churn Rate`, `High-Risk Customers`, `Monthly Revenue at Risk`), grouped aggregations, tenure trends, and the sorted High-Risk table.
- **`update_dashboard(...)`**: Triggered by user filter changes (`segment-filter`, `contract-filter`, `risk-filter`), manual refresh (`refresh-db-btn`), or periodic polling (`dcc.Interval` every 60 seconds).

---

## 5. Repository Structure & Collaboration Standards

```text
Customer-Churn-Intelligence-Retention-System/
├── docs/                           # Project documentation, User Manual, Technical Docs, Infographic & Slides
├── models/                         # Serialized churn_model.joblib & model_metadata.json
├── notebooks/                      # Cleaning, EDA, modeling.ipynb, and dashboard.ipynb
├── sql/                            # 01_schema.sql, 02_load_data.sql, 03_unified_query.sql, 04_analysis_queries.sql
├── ipynb_to_sql.py                 # Utility script to extract SQL files from Jupyter Notebooks
├── telco_churn.db                  # Relational SQLite database
└── README.md                       # Setup, execution order, and project overview
```

- **Version Control:** Hosted on GitHub with a protected `main` branch, task-specific `feature/*` branches, mandatory Pull Request reviews, and Kanban tracking via GitHub Projects.