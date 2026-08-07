# Bank Loan Portfolio Analysis (SQL)

SQL analysis of a **38,576-loan** consumer lending portfolio (~$436M funded), built in
**PostgreSQL**. The project answers the questions a lending analyst actually cares about:
how healthy is the portfolio, where is the risk concentrated, and how is it trending.

**Stack:** PostgreSQL · SQL (CTEs, window functions, conditional aggregation)

---

## Dataset

- **Source:** Bank Loan Report dataset (Kaggle), `financial_loan.csv`
- **Grain:** one row per loan
- **Size:** 38,576 loans, 24 columns
- **Key fields:** `loan_amount`, `total_payment`, `int_rate`, `grade`, `sub_grade`,
  `loan_status`, `purpose`, `term`, `issue_date`, `address_state`, `dti`

---

## Key findings

| Metric | Value |
|---|---|
| Total loan applications | 38,576 |
| Total funded | $435.8M |
| Total received | $473.1M |
| Average interest rate | 12.05% |
| Average DTI | 13.33% |
| Charged-off (bad loan) rate | **13.82%** |

**Risk rises steeply with loan grade.** Charge-off rate climbs monotonically from
**5.7% (Grade A)** to **31.3% (Grade G)** — the lowest grade defaults at roughly 5.5x
the rate of the highest. This is the portfolio's central risk signal.

| Grade | Loans | Charged off | Bad-loan rate |
|---|---|---|---|
| A | 9,689 | 552 | 5.70% |
| B | 11,674 | 1,343 | 11.50% |
| C | 7,904 | 1,266 | 16.02% |
| D | 5,182 | 1,072 | 20.69% |
| E | 2,786 | 691 | 24.80% |
| F | 1,028 | 311 | 30.25% |
| G | 313 | 98 | 31.31% |

**Other insights:**
- **Concentration risk:** debt consolidation accounts for ~47% of funded amount
  ($232M of $436M) — the book is heavily concentrated in a single loan purpose.
- **Net-positive but fragile:** the portfolio received more than it funded ($473M vs
  $436M), but the bad-loan segment lost ~$28M (received $37.3M on $65.5M funded). The
  good-loan segment carries the whole book.
- **Steady growth:** monthly applications rose ~85% over the year (2,332 in Jan to
  4,314 in Dec).
- **Term mix:** 36-month loans dominate (73% of loans); the rest are 60-month.

---

## Repository structure

```
.
├── sql/
│   ├── schema.sql      # table definition matching the source CSV
│   └── analysis.sql    # 8 analytical queries (KPIs, risk, trend, breakdowns)
└── README.md
```

---

## How to run

```bash
# 1. create the database
createdb bank_loan

# 2. day-first dates in the source file, so set the datestyle
psql bank_loan -c "ALTER DATABASE bank_loan SET datestyle = 'ISO, DMY';"

# 3. create the schema
psql bank_loan -f sql/schema.sql

# 4. load the data (adjust the path to your CSV)
psql bank_loan -c "\copy loans FROM 'financial_loan.csv' WITH (FORMAT csv, HEADER true, NULL '')"

# 5. run the analysis
psql bank_loan -f sql/analysis.sql
```

---

## Techniques used

- **Window functions** — percentage-of-total (`SUM(COUNT(id)) OVER ()`) and a
  cumulative funded total (`SUM(SUM(loan_amount)) OVER (ORDER BY grade)`).
- **Conditional aggregation** — `COUNT(*) FILTER (WHERE loan_status = 'Charged Off')`
  for the per-grade default rate.
- **CTE** — to compute per-grade totals before deriving the bad-loan rate.
- **Date bucketing** — `DATE_TRUNC('month', issue_date)` for the month-over-month trend.
- **Data-quality handling** — source dates were `DD-MM-YYYY`; resolved via
  `datestyle = 'ISO, DMY'` at load time.

---

## Next steps

- Interactive dashboard (Tableau) over the same queries for visual KPI reporting.
