
# Loan Default Analysis and Risk Dashboard

End-to-end banking and credit risk analytics project analyzing **39,717 public Lending Club loans** (`$445.60M` total principal) across **Python**, **Oracle SQL**, and **Power BI**, with full cross-tool KPI reconciliation.

---

## Executive Snapshot (Reconciled Across Python, SQL & DAX)

| Metric | Value | Notes |
|---|---:|---|
| **Total Loan Applications** | `39,717` | Issued loans (`Jun 2007 – Dec 2011`) |
| **Total Loan Amount** | `$445,602,650.00` | Mean ticket: `$11,219.44` |
| **Total Defaulted Loans** | `5,627` | `loan_status = 'Charged Off'` (`$68.11M` exposure) |
| **Overall Default Rate (Portfolio Basis)** | `14.17%` | `5,627 / 39,717` (all issued loans) |
| **Closed-Loan Default Rate (Resolved Basis)** | `14.59%` | `5,627 / 38,577` (excludes `1,140` active `Current` loans) |
| **Net Principal Recovery Rate** | `5.55%` | `$3.78M` recovered on `$68.11M` defaulted principal |

---

## Architecture & Repository Structure

```text
Loan_Data_Analysis/
├── data/
│   ├── raw/loan.csv                         # Public Lending Club dataset (39,717 x 111)
│   └── processed/
│       ├── loans_clean.csv                  # Cleaned analytical dataset (39,717 x 62)
│       ├── oracle_tables/                   # Star-schema CSVs (dim_grade, dim_purpose, dim_borrowers, fact_loans)
│       ├── python_reconciliation_metrics.json
│       └── sql_reconciliation_metrics.json
├── notebooks/
│   └── 01_loan_cleaning_and_eda.ipynb       # Interactive cleaning & EDA notebook
├── src/
│   ├── utils/risk_rules.py                  # Shared bands, mappings & scorecard logic
│   ├── 01_inspect_data.py                   # Raw profiling & schema audit
│   ├── 02_clean_and_validate.py             # Cleaning, DQ report & feature engineering
│   ├── 03_sql_execution_and_reconciliation.py # Warehouse load, dynamic SQL verification & tie-out
│   ├── 04_build_dashboard_and_reconcile.py  # DAX verification, 3-way report & HTML preview
│   ├── 05_generate_charts.py                # Analytical chart exports (docs/images/)
│   └── 06_build_powerbi_project.py          # TMDL & PBIR generator for .pbip/.pbix
├── sql/
│   ├── 01_ddl_schema.sql                    # Oracle star-schema DDL + constraints + indexes
│   ├── 02_load_data.sql                     # Oracle bulk load & DBMS_STATS script
│   ├── 03_data_validation.sql               # PK/FK integrity, domain & risk-score checks
│   ├── 04_analytical_queries.sql            # Grade, Income Band, Purpose, Risk Band & Cohort SQL
│   ├── 05_powerbi_views.sql                 # Reporting views for Power BI
│   ├── 06_reconciliation.sql                # Oracle SQL KPI reconciliation queries
│   └── ctl/*.ctl                            # SQL*Loader control files
├── powerbi/
│   ├── banking_risk_theme.json              # Executive banking color theme
│   ├── dax_measures.dax                     # Reconciled DAX KPI library
│   ├── power_query_m_script.m               # Oracle & CSV Power Query M connectors
│   ├── POWER_BI_BUILD_GUIDE.md              # Step-by-step .pbix assembly & 4 drill-downs
│   ├── Loan_Default_Risk_Dashboard.pbix     # Packaged Power BI Desktop workbook (slicers & 4 drill-downs)
│   ├── Loan_Default_Risk_Dashboard.pbip     # Power BI Project (TMDL semantic model + PBIR layout)
│   └── interactive_risk_dashboard.html      # Browser-ready interactive dashboard (4 drill-downs)
└── docs/
    ├── 01_problem_statement_and_kpis.md
    ├── 02_data_dictionary.md
    ├── 03_er_diagram.md
    ├── 04_data_quality_report.md
    ├── 05_reconciliation_report.md
    ├── 06_business_insights.md
    └── 07_demo_video_plan.md
```

---

## Reproducible Quickstart

1. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Inspect the raw dataset:**
   ```bash
   python src/01_inspect_data.py
   ```
3. **Clean, validate, and engineer risk features:**
   ```bash
   python src/02_clean_and_validate.py
   ```
4. **Load relational star-schema warehouse & run Python-vs-SQL reconciliation:**
   ```bash
   python src/03_sql_execution_and_reconciliation.py
   ```
   *(To run against live Oracle Database, execute `sql/01_ddl_schema.sql`, load via `sql/ctl/*.ctl`, run `sql/03_data_validation.sql` – `06_reconciliation.sql`, or pass `--target oracle` with `ORACLE_USER`, `ORACLE_PASSWORD`, `ORACLE_DSN` set.)*
5. **Verify DAX measures, generate 3-way reconciliation report & interactive preview:**
   ```bash
   python src/04_build_dashboard_and_reconcile.py
   ```
6. **Power BI Desktop Dashboard:**
   - Open `powerbi/Loan_Default_Risk_Dashboard.pbix` directly in Power BI Desktop (or open `powerbi/Loan_Default_Risk_Dashboard.pbip` for TMDL/PBIR source editing), or open `index.html` / `powerbi/interactive_risk_dashboard.html` in any browser for the interactive HTML/CSS dashboard with 4 drill-downs and 8 slicers.

---

## Key Risk Stratification Highlights

- **By Loan Grade:** Default rate rises monotonically from **5.97%** (`Grade A`) to **31.96%** (`Grade G`); Grades `B`–`D` drive `69.1%` of all defaults by count.
- **By Income Band:** Low-income borrowers (`<$30K`) default at **18.43%** vs **10.54%** for Upper-Middle (`$90K–$120K`).
- **By Loan Purpose:** `Small Business` leads all purposes at **25.98%** default rate; `Debt Consolidation` accounts for `46.9%` of loan volume (`14.84%` default rate).
- **By Composite Risk Band:** `1 - Low Risk` (**6.52%**), `2 - Moderate Risk` (**13.56%**), `3 - High Risk` (**21.33%**), `4 - Critical Risk` (**29.70%**).
- **By Term & Size:** `60-month` loans default at **22.60%** (more than double `36-month` loans at **11.09%**), and IQR-extreme jumbo loans (`>$29,250`) default at **20.57%** vs **13.96%** for standard loans.
