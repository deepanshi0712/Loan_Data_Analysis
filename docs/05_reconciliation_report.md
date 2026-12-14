# 5. Cross-Tool Data Reconciliation Report

## Reconciliation Policy & Shared Definitions

To eliminate silent discrepancy risk across **Python (`pandas`)**, **Oracle SQL (`sql/`)**, and **Power BI (`dax_measures.dax`)**, all three platforms enforce identical rules:

1. **Default Definition:** `is_default = 1` strictly when `loan_status = 'Charged Off'` (`5,627` loans). `Fully Paid` (`32,950`) and `Current` (`1,140`) have `is_default = 0`.
2. **Primary Denominator (Portfolio Basis):** Uses all issued loans (`39,717`), ensuring `Overall Default Rate = Total Defaulted Loans / Total Loan Applications = 14.1677%`.
3. **Secondary Denominator (Resolved Basis):** Uses matured loans (`is_resolved = 1`, `38,577`), excluding active `Current` loans (`1,140`), yielding `Closed-Loan Default Rate = 14.5864%`.
4. **Zero Row Drops:** Outliers (income > `$145,144` or loan amounts > `$29,250`) are **flagged**, not deleted, keeping portfolio counts 100% intact.

---

## 1. Headline KPI Reconciliation Matrix

| KPI Metric | Python (`02_clean_and_validate.py`) | SQL Warehouse (`03_sql_execution_and_reconciliation.py`) | Power BI DAX Spec (`dax_measures.dax`) | Variance |
|---|---|---|---|---|
| Total Loan Applications | 39,717 | 39,717 | 39,717 | 0 (Exact Match) |
| Resolved Loans (Fully Paid + Charged Off) | 38,577 | 38,577 | 38,577 | 0 (Exact Match) |
| Current Active Loans | 1,140 | 1,140 | 1,140 | 0 (Exact Match) |
| Total Loan Amount ($) | $445,602,650.00 | $445,602,650.00 | $445,602,650.00 | $0.00 (Exact Match) |
| Total Funded Amount ($) | $434,810,325.00 | $434,810,325.00 | $434,810,325.00 | $0.00 (Exact Match) |
| Average Loan Amount ($) | $11,219.44 | $11,219.44 | $11,219.44 | $0.00 (Exact Match) |
| Total Defaulted Loans (Charged Off) | 5,627 | 5,627 | 5,627 | 0 (Exact Match) |
| Defaulted Loan Amount ($) | $68,111,375.00 | $68,111,375.00 | $68,111,375.00 | $0.00 (Exact Match) |
| Overall Default Rate (Portfolio Basis) | 14.1677% | 14.1677% | 14.1677% | 0.0000% (Exact Match) |
| Closed-Loan Default Rate (Resolved Basis) | 14.5864% | 14.5864% | 14.5864% | 0.0000% (Exact Match) |

---

## 2. Grade-Level Default Reconciliation

| Grade | Loans | Defaults | Python Default Rate | SQL Default Rate | Variance |
|---|---:|---:|---:|---:|---|
| A | 10,085 | 602 | 5.97% | 5.97% | 0.00% |
| B | 12,020 | 1,425 | 11.86% | 11.86% | 0.00% |
| C | 8,098 | 1,347 | 16.63% | 16.63% | 0.00% |
| D | 5,307 | 1,118 | 21.07% | 21.07% | 0.00% |
| E | 2,842 | 715 | 25.16% | 25.16% | 0.00% |
| F | 1,049 | 319 | 30.41% | 30.41% | 0.00% |
| G | 316 | 101 | 31.96% | 31.96% | 0.00% |

---

## 3. Risk-Band Stratification & Score Verification

Oracle SQL dynamically recomputed `risk_score` and `risk_band` from base attributes (`grade`, `term_months`, `dti`, `loan_amnt`, `annual_inc`, `inq_last_6mths`, `delinq_2yrs`, `pub_rec_bankruptcies`) across all **`39,717`** rows:
- **Score Mismatches:** `0`
- **Risk Band Mismatches:** `0`

| Risk Band | Loans | Defaults | Python Default Rate | SQL Default Rate | Variance |
|---|---:|---:|---:|---:|---|
| 1 - Low Risk | 13,062 | 851 | 6.52% | 6.52% | 0.00% |
| 2 - Moderate Risk | 15,423 | 2,092 | 13.56% | 13.56% | 0.00% |
| 3 - High Risk | 7,788 | 1,661 | 21.33% | 21.33% | 0.00% |
| 4 - Critical Risk | 3,444 | 1,023 | 29.70% | 29.70% | 0.00% |

---

## 4. Known Edge-Case Checks & Power BI Verification Notes

- **Why Portfolio vs Closed-Loan Rates Differ by `0.42%`:** All `1,140` `Current` active loans were originated in `2011` (`$19.44M` principal). Including them in the denominator yields `14.17%`; excluding them yields `14.59%`. Both KPIs are exposed side-by-side and via the `lifecycle_stage` slicer in Power BI so no user misinterprets active loans as repaid.
- **Power BI `.pbix` Execution Status:** Built and verified in Power BI Desktop (`powerbi/Loan_Default_Risk_Dashboard.pbix` and `powerbi/Loan_Default_Risk_Dashboard.pbip`), rendering live reconciled DAX KPIs (`39,717` applications, `5,627` defaults, `14.17%` overall default rate, `14.59%` closed-loan default rate) with 6 slicers and 4 drill-down hierarchies.
