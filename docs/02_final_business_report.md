# Final Business Report: Customer Churn Analysis

## Executive Summary
About **1 in 4 customers (26.54%, 1,869 of 7,043) has left the company**. Churn is not random: it is concentrated among **new customers, customers on month-to-month contracts, customers paying higher monthly bills and customers without online security or tech support**. A predictive model can flag at-risk customers with roughly **80% recall**, allowing the retention team to focus on a small, high-risk group instead of the whole customer base.

**Recommended actions:** focus retention on the first year, move customers to longer contracts, bundle security and support services, and encourage automatic payments.

## 1. Business Problem
The company is losing customers and does not know who is at risk or why. This project analyses customer data to find the drivers of churn and builds a model to predict it. See `01_business_problem.md` for the full definition.

## 2. Data and Method
- **Data:** 7,043 customers from four SQL tables (customers, subscriptions, transactions, support) joined into one dataset.
- **Cleaning:** 11 missing billing values (customers with zero tenure) were filled; inconsistent labels ("No internet service", "No phone service") were merged into "No"; no duplicates or outliers were found.
- **Analysis:** churn rate by segment, statistical tests (chi-square, Mann-Whitney) and correlation analysis.
- **Modeling:** four classifiers compared on the same train/test split (80/20, stratified).

## 3. Key Findings

### 3.1 New customers churn the most
Churned customers had a median tenure of **10 months** versus **38 months** for retained customers. Early months are the highest-risk period.

### 3.2 Contract type is the strongest driver
`contract_type` has the strongest association with churn (Cramér's V = 0.41). Customers on month-to-month contracts have no commitment and are the most exposed group.

### 3.3 Higher bills go with higher churn
Churned customers pay more per month (average **$74.44** vs **$61.27**).

### 3.4 Security and support services go with lower churn
Customers with online security or tech support churn at **17.1%**, versus **33.4%** for those without either.

### 3.5 Payment and internet service matter
`internet_service` (V = 0.32) and `payment_method` (V = 0.31) are strongly associated with churn. Customers on automatic payment churn less.

### 3.6 Gender does not matter
There is no relationship between gender and churn (p = 0.49).

## 4. Predictive Model
*(Preliminary results on the 1,409-customer test set. Update after the final run.)*

| Model | F1 | Recall | ROC-AUC |
|---|---|---|---|
| **Logistic Regression** (selected) | 0.621 | 0.789 | 0.843 |
| SVM | 0.623 | 0.773 | 0.831 |
| Decision Tree | 0.619 | 0.733 | 0.823 |
| KNN | 0.606 | 0.850 | 0.828 |

**Why Logistic Regression:** highest ROC-AUC, competitive F1, high recall, and its coefficients are easy to explain to business users.

**What it means in practice:** the model catches about 79% of customers who will churn. Precision is about 51%, so roughly half of flagged customers would have left anyway. This is acceptable when the retention offer is cheap relative to losing a customer.

*TODO: add the top model drivers (Logistic Regression coefficients) and the confusion matrix after the final run.*

## 5. Recommendations

| # | Action | Evidence |
|---|---|---|
| 1 | Run a **first-year retention program** (onboarding, check-ins, early offers) | Churners leave after a median of 10 months |
| 2 | **Incentivize 1–2 year contracts** with discounts or perks | Contract type is the strongest driver |
| 3 | **Bundle online security and tech support** into plans or trials | Churn is 17.1% with them vs 33.4% without |
| 4 | **Encourage automatic payment** | Lower churn on automatic payment methods |
| 5 | **Review pricing** for high-bill customers | Churners pay about $13 more per month |
| 6 | Use the **high-risk list** to prioritize outreach | Model flags ~79% of churners |

## 6. Limitations
- Results show **association, not causation**. For example, security services may not reduce churn by themselves; engaged customers may simply buy more services.
- The dataset has no dates, so churn trends are analysed by tenure, not by calendar time.
- Model performance is moderate (precision about 51%); it should guide prioritization, not automatic decisions.
- The model was tuned on one train/test split and the decision threshold (0.5) was not tuned to business costs.
- Predictions should be monitored over time, since customer behavior and pricing change.

## 7. Next Steps
1. Choose the decision threshold using the real cost of a retention offer versus a lost customer.
2. Test the recommendations with a small pilot and measure the change in churn.
3. Retrain the model periodically with fresh data.

## 8. Project Deliverables
SQL scripts, data dictionary, analysis notebooks, model comparison, interactive dashboard and this report are in the project repository (see `README.md`).
