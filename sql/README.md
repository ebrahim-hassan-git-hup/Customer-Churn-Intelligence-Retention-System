# Phase 1: Database Management & SQL Pipeline

This documentation explains the functionality of the `ipynb_to_sql.py` utility script, the relational database structure, and the required execution order for the SQL scripts in the Customer Churn Intelligence & Retention System.

---

## 1. Overview of `ipynb_to_sql.py`

`ipynb_to_sql.py` is a lightweight automation script designed to extract pure SQL queries and documentation from Jupyter Notebooks (`.ipynb`) and convert them into standalone `.sql` files stored inside the `sql/` directory.

### How It Works
1. **Command-Line Arguments (`sys.argv[1:]`)**: Accepts one or more `.ipynb` file paths passed via the terminal.
2. **Cell Parsing (`convert(nb_path, out_path)`)**: Iterates through every cell in the Jupyter Notebook JSON structure:
   - **Markdown Cells**: Prefixes each line with `-- ` so explanatory notes and section headers are preserved as valid SQL comments.
   - **Code Cells with `%%sql`**: Strips the magic command header and extracts the entire multi-line SQL block.
   - **Code Cells with `%sql`**: Extracts single-line SQL queries (while ignoring connection setup commands like `%sql sqlite...`).
   - **Pure Python / Setup Cells**: Skips non-SQL cells and logs their cell indices (`skipped`).
3. **Output Generation**: Writes the cleaned comments and SQL statements into `sql/<notebook_name>.sql` and prints a summary of skipped cells.

### Usage Example
```bash
python ipynb_to_sql.py 01_schema.ipynb 02_load_data.ipynb 03_unified_query.ipynb 04_analysis_queries.ipynb
```

---

## 2. File Execution Order

To build the SQLite database (`telco_churn.db`), populate the tables, generate the unified dataset, and run exploratory analysis, execute the SQL scripts in the following strict sequence:

```text
01_schema.sql  ──▶  02_load_data.sql  ──▶  03_unified_query.sql  ──▶  04_analysis_queries.sql
```

### Step-by-Step Breakdown

| Order | File Name | Purpose | Key Operations & Outputs |
| :---: | :--- | :--- | :--- |
| **1** | `01_schema.sql` | **Database Schema Creation** | Enables foreign key constraints (`PRAGMA foreign_keys = ON`), drops existing tables if present, creates the 4 normalized relational tables (`customers`, `subscriptions`, `transactions`, `support`) linked via `customer_id`, creates an index on `transactions(customer_id)`, and verifies table structures. |
| **2** | `02_load_data.sql` | **Data Ingestion & Verification** | Populates the 4 normalized tables from the raw `Telco-Customer-Churn.csv` dataset, verifies row counts across all tables, and previews sample records. |
| **3** | `03_unified_query.sql` | **Feature Engineering & Unified Export** | Joins all 4 tables into a single flat analytical view (one row per customer) and engineers behavioral features (`tenure_group`, `num_addon_services`, `avg_monthly_spend`, `auto_pay`, and binary `churn` target). Exports the final dataset to `unified_customers.csv` for downstream machine learning modeling. |
| **4** | `04_analysis_queries.sql` | **Exploratory SQL Analysis** | Runs 5 business intelligence queries using `JOIN`, `GROUP BY`, `HAVING`, `CTE`s, and window functions (`RANK()`) to analyze churn by contract type, payment method, internet service, tech support impact, top-spending customers, and high-risk active subscribers. |