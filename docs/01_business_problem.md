# Business Problem Definition

## 1. Background
A subscription-based telecom company (home phone and internet services) is losing customers but has no systematic way to know **who** is likely to leave or **why**. Retention offers are currently untargeted, so budget is spent on loyal customers while at-risk customers go unnoticed.

## 2. Problem Statement
The company does not know which customer characteristics are associated with churn, and cannot identify customers at higher risk of leaving before they cancel.

## 3. Project Objective
Build an end-to-end churn analytics and prediction solution that:
1. Identifies churn patterns using SQL analysis, data cleaning and EDA.
2. Predicts customers at higher risk of churning using classification models.
3. Presents the findings in an interactive dashboard with a high-risk customer list.
4. Gives the business clear, actionable retention recommendations.

## 4. Stakeholders

| Stakeholder | Interest |
|---|---|
| Retention / Customer Success team | Who to contact first, and with what offer |
| Marketing | Which segments and contract types to target with campaigns |
| Product / Pricing | Whether pricing, contracts or add-on services influence churn |
| Management | Overall churn rate, trend and expected impact of retention actions |

## 5. Business KPIs

| KPI | Definition |
|---|---|
| Churn rate | Churned customers / total customers (baseline: **26.54%**) |
| Churn rate by segment | Churn rate by contract type, internet service, tenure group, payment method |
| Average tenure of churned vs retained customers | Median months with the company |
| Recall of the churn model | Share of real churners that the model flags |
| High-risk customer count | Customers with predicted churn probability above the chosen threshold |

## 6. Analytical Questions
1. What is the overall churn rate, and how does it vary by subscription type and customer segment?
2. Which customer characteristics are most strongly associated with churn?
3. At what point in the customer lifecycle is churn risk highest?
4. Do add-on services (online security, tech support) relate to lower churn?
5. Can we predict which customers are likely to churn, and how reliably?
6. Which customers should the retention team contact first?

## 7. Success Criteria
*(Project targets, adjust if needed.)*
- Data cleaned with all missing and inconsistent values documented and justified.
- At least four classification models compared on the same train/test split.
- Selected model reaches **ROC-AUC ≥ 0.80** and **recall ≥ 0.75** on the held-out test set.
- Dashboard shows churn rate, churn by segment, churn by subscription type, churn trend and a high-risk customer list.
- Findings explained in plain business language for non-technical stakeholders.

## 8. Data Sources
IBM Telco Customer Churn dataset (7,043 customers). It is loaded into a relational SQLite database with four tables and joined into one customer-level dataset:

| Table | Content |
|---|---|
| `customers` | Demographics and tenure |
| `subscriptions` | Phone / internet services, contract type, churn label |
| `transactions` | Payment method, paperless billing, monthly and total charges |
| `support` | Tech support subscription |

See `DATA_DICTIONARY.md` for all columns.

## 9. Scope and Approach
SQL analysis → data cleaning and EDA → feature engineering → classification models (Logistic Regression, KNN, Decision Tree, SVM) → model comparison → dashboard → business report.

## 10. Assumptions and Limitations
- The dataset has no calendar dates, so churn "trends" are analysed by customer **tenure** rather than over calendar time.
- The data is a public sample, used here as a realistic stand-in for a company's customer database.
- Churn is associated with the factors found, which does **not** prove they cause it.
- Model predictions are risk estimates for prioritizing retention work. They should support human decisions, not be used to deny service or treat customers unfairly.
