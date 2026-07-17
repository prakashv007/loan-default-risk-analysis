# Loan Default Risk & Portfolio Segmentation Analysis

An end-to-end data analysis project that identifies which borrower segments carry the highest
default risk — and, more importantly, which segments pose the biggest **financial exposure** to
a lending company. Built using Python, SQL, a machine learning model, and a Power BI dashboard.

## Business Problem

> Which types of borrowers are most likely to default, and how much money is the company at risk
> of losing from each group? Based on that, which loan segments should be approved more
> cautiously, and which are safe to expand?

## Dataset

**LendingClub Loan Data (2007–2015)** — public dataset, ~2.26 million loan records, 145 columns.
Source: Kaggle.

## Tech Stack

| Stage | Tool |
|---|---|
| Data cleaning & feature prep | Python (pandas) |
| Segmentation analysis | MySQL |
| Predictive modeling | Python (scikit-learn — Logistic Regression) |
| Dashboard | Power BI (live-connected to MySQL) |

## Project Pipeline

```
Raw data (Kaggle)
      │
      ▼
Python: clean, filter, engineer target column  →  cleaned_loan_data.csv
      │
      ▼
MySQL: segment-level analysis (default rate + money at risk by segment)
      │
      ▼
Python: logistic regression model, tuned for business-relevant recall
      │
      ▼
Power BI: interactive dashboard combining SQL findings + model insights
```

## Key Finding

Across **every segment examined** — credit grade, loan purpose, and income bracket — the segment
with the *highest default rate* was never the segment causing the most *total financial loss*.
High-volume, moderate-risk segments consistently posed a bigger real-money threat than
low-volume, high-risk segments.

| Segment | Highest Default Rate | Highest Total Amount Defaulted |
|---|---|---|
| Credit Grade | G — 50.07% | **C — ₹122.4 Cr** |
| Loan Purpose | small_business — 29.75% | **debt_consolidation — ₹260.8 Cr** |
| Income Bracket | Below ₹30k — 24.57% | **₹30k–60k — ₹143.9 Cr** |

**Recommendation:** Risk management decisions should prioritize total ₹ exposure, not default
percentage alone. A segment with a lower default rate but very high loan volume can represent a
far greater risk to the company than a segment with a high rate but low volume.

## Other Findings

- **Loan term is a strong, standalone risk signal**: 60-month loans default at **more than 2x**
  the rate of 36-month loans (32.56% vs 16.09%).
- **Number of open credit accounts** shows only a mild, weak correlation with default (18.36%
  for 0–5 accounts up to 22.76% for 21+) — a far weaker signal than grade, purpose, or term.

## Machine Learning Model

A logistic regression model was trained to predict the probability of default, using borrower
and loan attributes known **at the time of loan approval only** (no data leakage from
post-origination fields like payment history or recoveries).

- **Class imbalance** (only ~20% of loans defaulted) was addressed using `class_weight='balanced'`.
- **Decision threshold tuned to 0.4** (instead of the default 0.5) — a deliberate business
  trade-off: missing an actual defaulter costs the company the full loan amount, while a false
  alarm only costs some extra review effort on a safe borrower. This threshold catches **83%**
  of actual defaulters.
- **Model validation**: the model's top risk-increasing features (60-month term, grade
  E/F/G, small_business purpose) and top risk-decreasing feature (grade A) independently
  confirmed the same patterns found in the SQL segmentation analysis — giving confidence that
  these are genuine, learnable risk signals rather than coincidence.

| Metric (threshold = 0.4) | Value |
|---|---|
| Recall (defaulters caught) | 83% |
| Precision | 27% |
| Accuracy | 52% |

## Dashboard

The Power BI dashboard is live-connected to the MySQL database (auto-refreshes if underlying
data changes) and includes:
- Default rate & total amount defaulted by credit grade
- Default rate & total amount defaulted by loan purpose (treemap)
- Default rate by loan term
- Default rate by U.S. state (map)
- Top-level KPIs: total loans analyzed, overall default rate, total defaulted loan amount
- Interactive credit grade slicer for drill-down

## Repository Structure

```
├── data/
│   ├── loan.csv                  # raw dataset (from Kaggle)
│   └── cleaned_loan_data.csv     # cleaned dataset (output of data_cleaning.py)
├── python/
│   ├── data_cleaning.py          # column selection, null handling, target creation
│   └── model_training.py         # encoding, scaling, train/test split, logistic regression
├── sql/
│   └── segmentation_queries.sql  # all segmentation analysis queries
└── power BI/
    └── Loan_Default_Risk_Dashboard.pbix
```

## How to Reproduce

1. Download `loan.csv` from Kaggle and place it in `data/`
2. Run `python/data_cleaning.py` to generate `cleaned_loan_data.csv`
3. Load the cleaned CSV into MySQL (`LOAD DATA INFILE` recommended over the GUI import wizard —
   dramatically faster for large files) and run the queries in `sql/segmentation_queries.sql`
4. Run `python/model_training.py` to train and evaluate the logistic regression model
5. Open the `.pbix` file in Power BI Desktop, connect it to your local MySQL instance, and refresh

## Skills Demonstrated

- Data cleaning at scale (2.2M+ rows), including avoiding data leakage
- SQL aggregation and business-focused segmentation analysis
- Handling class imbalance and making business-driven precision/recall trade-offs in ML
- Cross-validating findings across independent tools (SQL vs. ML feature importance)
- End-to-end BI dashboard design connected to a live database