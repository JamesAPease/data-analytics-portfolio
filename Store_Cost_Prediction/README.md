# Store Cost Prediction Models

Predicts expected monthly food and labor costs for each store from revenue and operating company, then flags store-months whose actual costs break from the prediction.

This is a portfolio version of a model I run in production at a 200+ location restaurant franchisee. The production version reads multi-year ledger data from Azure SQL and loads Random Forest predictions back to SQL Server for Power BI reporting each month-end. This version generates **synthetic data with the same shape**, so it runs anywhere without credentials or confidential data.

For the business context, see the [Financial Data Pipeline case study](../Financial_Data_Pipeline).

## Pipeline

1. Generate long-format ledger data: one row per store, account, and month
2. Join to a chart of accounts and a store master table
3. Aggregate and pivot to one row per store-month, with a column per cost category
4. Train Linear Regression, Ridge (alpha tuned with `GridSearchCV`), and Random Forest models
5. Compare models on RMSE and R², then flag store-months where actual labor cost is more than 8% off the prediction

## Results

On production data, the models reach R² of 0.94 for food cost and 0.87 for labor cost. On the synthetic data, which is built from a simpler underlying relationship, the linear models score higher than the Random Forest:

| Target | Model | RMSE | R² |
|---|---|---|---|
| Food Cost | Linear Regression | 2,125 | 0.970 |
| Food Cost | Ridge (tuned) | 2,125 | 0.970 |
| Food Cost | Random Forest | 2,521 | 0.958 |
| Store Level Labor | Linear Regression | 3,377 | 0.904 |
| Store Level Labor | Ridge (tuned) | 3,377 | 0.904 |
| Store Level Labor | Random Forest | 4,119 | 0.856 |

## Run It

```bash
pip install -r requirements.txt
python cost_prediction.py
```

The script prints the model comparison and the top labor-cost outliers.

**Stack:** Python, pandas, NumPy, scikit-learn
