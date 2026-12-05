# PesaPap Growth Analytics

## Project Overview

This project analyses simulated PesaPap user and transaction data to understand customer activity, transaction performance, retention and conversion. It uses Python, Pandas, SQLite and SQL to generate business insights and support data-driven growth recommendations.

## Database Tables

The project uses three SQLite tables:

| Table | Description | Primary Key | Foreign Key |
|---|---|---|---|
| users | Registered users, signup dates, counties and acquisition channels | user_id | None |
| transactions | User transactions, dates, products and amounts | txn_id | user_id references users.user_id |
| experiment | Experiment group assignments and conversion outcomes | user_id | user_id references users.user_id |

## Project Files

- `generate_data.py` – Generates the simulated datasets using random seed 77.
- `sql/queries.sql` – Contains SQL validation and business analysis queries.
- `pesapap_analysis.ipynb` – Performs database creation, KPI analysis, RFM segmentation, cohort retention and A/B experiment analysis.
- `reports/growth_memo.md` – Summarises findings, business impact, recommendations and caveats.
- `requirements.txt` – Lists the required Python libraries.
- `.gitignore` – Excludes generated CSV files, database files and temporary files.

## How to Run

1. Clone or download this repository.
2. Install the required libraries:

   ```bash
   pip install -r requirements.txt
   ```

3. Generate the datasets:

   ```bash
   python generate_data.py
   ```

4. Open `pesapap_analysis.ipynb` in Google Colab or Jupyter Notebook.
5. Run all notebook cells from top to bottom.
6. Review the SQL query outputs, KPI scorecard, RFM segments, cohort retention and experiment findings.

## Headline Recommendation

Group B achieved a conversion rate of 13.81%, compared with 10.46% for Group A, representing a relative lift of 31.96%. The difference was statistically significant at the 5% level. PesaPap should consider further controlled testing of the Group B approach while monitoring conversion and customer retention.

## Data and Limitations

The datasets are simulated and contain 3,000 users, 12,000 transactions and 3,000 experiment assignments. Transactions recorded before the corresponding signup dates were excluded from valid transaction analysis. June 2026 retention figures are incomplete because the available transaction data ends on 13 June 2026.

The findings should be validated using actual business data before implementation.
