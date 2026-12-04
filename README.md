# Customer Churn Intelligence & Retention System

End-to-end churn analytics project: SQL analysis → data cleaning & EDA → classification models → (dashboard, report).

**Dataset:** IBM Telco Customer Churn (7,043 customers, 21 raw columns). Overall churn rate: 26.54%.

## Quick start

```bash
git clone <repo-url>
cd <repo-folder>

python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

Tested with Python 3.10+.

### Option A — run the SQL phase with one command
```bash
python run_sql_pipeline.py
```
Builds `database/telco_churn.db` from `sql/01_schema.sql`, loads the CSV, runs `sql/03_unified_query.sql`, saves `data/processed/unified_customers.csv`, and prints the results of `sql/04_analysis_queries.sql`.

### Option B — run the notebooks
```bash
jupyter notebook
```
Open the notebooks in `notebooks/` and run them **in order**. The generated files are already included in `data/processed/`, so you can also start from any notebook.

| # | Notebook | Purpose | Output |
|---|---|---|---|
| 1 | `05_cleaning_eda_preparation.ipynb` | Cleaning, EDA, feature engineering, encoding | `clean_customers.csv`, `train_encoded.csv`, `test_encoded.csv`, `test_customers_readable.csv`, `models/preprocessor.joblib` |
| 2 | `06_modeling.ipynb` | Logistic Regression, KNN, Decision Tree, SVM + comparison | `models/churn_model.joblib`, `data/processed/churn_predictions.csv` |
| 3 | `07_dashboard.ipynb` | Interactive Plotly Dash dashboard | opens at http://127.0.0.1:8050 |

Plain `.sql` versions of the SQL scripts are in `sql/` (they are run by `run_sql_pipeline.py`).

### Dashboard
Open `notebooks/07_dashboard.ipynb`, run all cells, then open http://127.0.0.1:8050 in your browser. It reads `data/processed/churn_predictions.csv` (held-out test set with predicted churn probabilities).

## Repository structure

```
├── data/
│   ├── raw/Telco-Customer-Churn.csv
│   └── processed/            # generated CSVs
├── database/telco_churn.db   # generated SQLite DB
├── sql/                      # .sql scripts
├── notebooks/                # cleaning/EDA, modeling and dashboard notebooks
├── docs/                     # business problem + final report
├── models/                   # saved preprocessor and model
├── run_sql_pipeline.py
├── requirements.txt
└── README.md
```

## Key findings
<!-- TODO: fill in after finalizing the models -->
- Contract type, tenure and protection services (online security / tech support) are the strongest churn drivers.
- Selected model: TODO (name, ROC-AUC, recall).

## Data dictionary
See [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md).

## Limitations
- No date column in the dataset, so churn "trends" are analysed by customer tenure rather than calendar time.
- Predictions are statistical estimates for prioritizing retention efforts, not certainties about individual customers.

## Dataset source
IBM Telco Customer Churn sample dataset (publicly available, e.g. on Kaggle).
