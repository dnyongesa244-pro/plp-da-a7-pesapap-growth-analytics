# PesaPap Growth Analytics

This project analyzes a seeded synthetic PesaPap dataset covering transactions from January 15 through June 13, 2026. It builds a SQLite database from the CSV inputs, runs the SQL analyses, evaluates signup-date data quality, summarizes KPIs and RFM segments, measures signup-cohort retention, and tests an A/B experiment.

## Data tables

| Table | Description | Primary key | Foreign keys |
| --- | --- | --- | --- |
| `users` | 3,000 registered users, signup dates, counties, and acquisition channels | `user_id` | None |
| `transactions` | Transaction date, product, amount, and associated user | `txn_id` | `user_id` → `users.user_id` |
| `experiment` | Experiment assignment and binary conversion outcome for each user | `user_id` | `user_id` → `users.user_id` |

The CSV generator creates one experiment row per user. The database load uses pandas `to_sql`; the key relationships above describe the data model and are not declared as SQLite constraints.

## How to run

From the repository root:

```bash
python -m pip install -r requirements.txt
python generate_data.py
jupyter notebook pesapap_analysis.ipynb
```

In Jupyter, choose **Restart Kernel and Run All** to rebuild `pesapap.db` from the generated CSVs and refresh every visible notebook output. The notebook reads all SQL statements from `sql/queries.sql`; run it from the repository root so its relative file paths resolve.

## Headline recommendation

Search produces the largest share of transaction value, while Agent has the highest average order value. Prioritize testing acquisition improvements in these channels, and run a controlled, cost-aware pilot before rolling out the higher-converting Group B treatment. The experiment suggests a 31.96% relative conversion lift, but the dataset contains no treatment-cost or margin fields, and the signup groups are imbalanced; confirm unit economics and validate the result before scaling.