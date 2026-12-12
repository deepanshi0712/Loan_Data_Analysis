# 1. Problem Statement & KPI Definitions

## Business Problem Statement

Consumer and personal lending institutions face direct credit losses when borrowers default (`Charged Off`) on issued loans. To strengthen underwriting policies, pricing (interest rates), and portfolio risk monitoring, leadership needs an end-to-end analytical solution that:

1. **Audits and standardizes raw loan application & performance data** into a reliable, queryable credit risk warehouse.
2. **Identifies structural drivers of default** across credit grades (`A`–`G`), borrower income tiers, loan purposes, debt-to-income ratios, loan terms, and geographic states.
3. **Establishes an explainable, reproducible Risk Band scorecard** that segments the portfolio into Low, Moderate, High, and Critical risk tiers.
4. **Delivers reconciled KPIs** across Python, Oracle SQL, and Power BI so executive and credit risk teams rely on a single source of truth.

---

## Dataset Scope & Default Definition

- **Source Dataset:** Public Lending Club Loan Dataset (`data/raw/loan.csv`, 2007–2011 historical issued loans, June 2007 – December 2011).
- **Raw Volume:** `39,717` issued loans across `111` raw columns (`33.20 MB`).
- **Loan Status Distribution (Verified):**
  - `Fully Paid`: `32,950` loans (successfully repaid in full)
  - `Charged Off`: `5,627` loans (written off as defaulted / uncollectible)
  - `Current`: `1,140` loans (active loans still in repayment at snapshot date)

### Reconciled Default Flag & Denominator Policy

To prevent silent metric drift between Python, Oracle SQL, and Power BI:

- **`is_default` (Binary Flag):** `1` when `loan_status = 'Charged Off'`, `0` when `loan_status IN ('Fully Paid', 'Current')`.
- **`is_resolved` (Lifecycle Flag):** `1` when `loan_status IN ('Fully Paid', 'Charged Off')`, `0` when `loan_status = 'Current'`.
- **Primary KPI Denominator (Portfolio Basis):** Uses **all issued loans (`39,717`)** so that:
  $$\text{Overall Portfolio Default Rate} = \frac{\text{Total Defaulted Loans}}{\text{Total Loan Applications}} = \frac{5,627}{39,717} = 14.17\%$$
- **Secondary KPI Denominator (Resolved / Closed-Loan Basis):** Excludes active `Current` loans (`1,140`) whose final outcome is not yet known:
  $$\text{Closed-Loan Default Rate} = \frac{\text{Total Defaulted Loans}}{\text{Resolved Loans}} = \frac{5,627}{38,577} = 14.59\%$$

Both metrics are explicitly modeled and reconciled across all three tools.

---

## Official KPI Definitions

| KPI Name | Business Definition | Formula |
|---|---|---|
| **Total Loan Applications** | Total number of issued loan records in the portfolio | `COUNT(loan_id)` |
| **Total Loan Amount** | Total principal requested/approved across all issued loans (USD) | `SUM(loan_amnt)` |
| **Total Funded Amount** | Total capital funded to borrowers (USD) | `SUM(funded_amnt)` |
| **Average Loan Amount** | Mean loan principal per application (USD) | `AVG(loan_amnt)` |
| **Total Defaulted Loans** | Count of loans that reached `Charged Off` status | `SUM(is_default)` |
| **Defaulted Loan Amount** | Gross principal exposure on defaulted loans (USD) | `SUM(CASE WHEN is_default = 1 THEN loan_amnt ELSE 0 END)` |
| **Overall Default Rate** | Share of total issued loans that defaulted (Portfolio Basis) | `SUM(is_default) / COUNT(loan_id)` |
| **Closed-Loan Default Rate** | Share of matured/resolved loans that defaulted | `SUM(is_default) / SUM(is_resolved)` |
| **Loan Default Rate by Grade** | Portfolio default rate segmented by Lending Club Grade (`A`–`G`) | `SUM(is_default) / COUNT(loan_id)` grouped by `grade` |
| **Average Interest Rate (%)** | Mean annual interest rate assigned at origination | `AVG(int_rate_pct)` |
| **Net Principal Recovery Rate** | Share of defaulted principal recovered post-charge-off | `SUM(recoveries) / SUM(defaulted_loan_amnt)` |
