# 2. Data Dictionary (`loan.csv` → `loans_clean.csv`)

## Raw Dataset Audit Summary

- **File:** `data/raw/loan.csv`
- **Dimensions:** `39,717` rows × `111` columns
- **100% Null Columns Dropped (`54` columns):** Fields introduced in later Lending Club vintages (e.g., `annual_inc_joint`, `dti_joint`, `mths_since_last_major_derog`, `tot_coll_amt`, `tot_cur_bal`, `open_acc_6m`, `total_rev_hi_lim`, `bc_util`, etc.) have `0` non-null values and carry no analytical signal in this 2007–2011 portfolio.
- **Zero-Variance Constant Columns Dropped (`9` columns):** `pymnt_plan` (`'n'`), `initial_list_status` (`'f'`), `collections_12_mths_ex_med` (`0.0`), `policy_code` (`1`), `application_type` (`'INDIVIDUAL'`), `acc_now_delinq` (`0`), `chargeoff_within_12_mths` (`0.0`), `delinq_amnt` (`0`), `tax_liens` (`0.0`).
- **High-Free-Text / URL Columns Excluded from Relational Warehouse (`2` columns):** `url` (Lending Club URL per ID) and `desc` (unstructured loan narrative, 32.59% missing) are excluded from the clean analytical CSV to keep Oracle SQL and Power BI storage lean and fast.

---

## Clean Analytical Columns & Business Meaning

### A. Identifiers & Origination Metadata

| Column Name | Clean Type | Raw Source | Business Meaning |
|---|---|---|---|
| `loan_id` | `INTEGER` (PK) | `id` | Unique Lending Club identifier assigned to each loan listing. |
| `member_id` | `INTEGER` | `member_id` | Unique identifier assigned to the borrower member account. |
| `issue_date` | `DATE` (`YYYY-MM-DD`) | `issue_d` | Month and year the loan was funded (parsed from `Mon-YY` to first day of month; range `2007-06-01` to `2011-12-01`). |
| `issue_year` | `INTEGER` | Derived | Origination calendar year (`2007`–`2011`). |
| `issue_month` | `INTEGER` | Derived | Origination month (`1`–`12`). |

### B. Loan Terms, Pricing & Purpose

| Column Name | Clean Type | Raw Source | Business Meaning |
|---|---|---|---|
| `loan_amnt` | `FLOAT` | `loan_amnt` | Listed loan amount requested by the borrower (USD, `$500`–`$35,000`). |
| `funded_amnt` | `FLOAT` | `funded_amnt` | Total amount committed to the loan at origination (USD). |
| `funded_amnt_inv` | `FLOAT` | `funded_amnt_inv` | Total amount committed by investors for the loan (USD). |
| `term_months` | `INTEGER` | `term` | Repayment duration in months (`36` or `60`), cleaned from whitespace-padded text (`' 36 months'`). |
| `int_rate_pct` | `FLOAT` | `int_rate` | Annual loan interest rate in percentage points (e.g., `10.65` from `'10.65%'`). |
| `installment` | `FLOAT` | `installment` | Monthly scheduled loan payment owed by the borrower (USD). |
| `grade` | `VARCHAR(2)` | `grade` | Lending Club assigned credit grade (`A` lowest risk to `G` highest risk). |
| `sub_grade` | `VARCHAR(4)` | `sub_grade` | Granular credit sub-grade (`A1`–`G5`, 35 levels). |
| `purpose` | `VARCHAR(40)` | `purpose` | Standardized borrower-stated category (`debt_consolidation`, `credit_card`, `small_business`, etc., 14 values). |
| `purpose_label` | `VARCHAR(50)` | Derived | Human-readable title-cased label for Power BI visuals (e.g., `Debt Consolidation`). |
| `loan_title` | `VARCHAR(200)` | `title` | Short borrower-entered loan title (`Unknown` imputed for 11 missing rows). |

### C. Borrower Profile & Income

| Column Name | Clean Type | Raw Source | Business Meaning |
|---|---|---|---|
| `annual_inc` | `FLOAT` | `annual_inc` | Self-reported annual income provided by borrower at registration (USD, `$4,000`–`$6,000,000`). |
| `annual_inc_capped` | `FLOAT` | Derived | Winsorized annual income capped at 99th percentile (`$235,000`) for outlier-resistant modeling while preserving raw `annual_inc`. |
| `emp_title` | `VARCHAR(150)` | `emp_title` | Borrower job title (`Not Provided` imputed for `2,459` missing rows). |
| `emp_length` | `VARCHAR(20)` | `emp_length` | Standardized employment tenure label (`Unknown` imputed for `1,075` missing rows). |
| `emp_length_years` | `FLOAT` | Derived | Numeric years of employment (`0` for `< 1 year`, `1`–`9`, `10` for `10+ years`, `NULL` for `Unknown`). |
| `home_ownership` | `VARCHAR(20)` | `home_ownership` | Home ownership status (`RENT`, `MORTGAGE`, `OWN`, `OTHER`; rare `NONE` [3 rows] standardized to `OTHER`). |
| `verification_status` | `VARCHAR(30)` | `verification_status` | Income verification state (`Not Verified`, `Verified`, `Source Verified`). |
| `zip_code` | `VARCHAR(10)` | `zip_code` | First 3 digits of borrower ZIP code (`xxx` anonymized suffix). |
| `addr_state` | `VARCHAR(2)` | `addr_state` | Two-letter US state abbreviation (`50` states/DC). |

### D. Credit Bureau History & Utilization

| Column Name | Clean Type | Raw Source | Business Meaning |
|---|---|---|---|
| `dti` | `FLOAT` | `dti` | Debt-to-Income ratio: monthly debt obligations (excl. mortgage) divided by self-reported monthly income (%). |
| `delinq_2yrs` | `INTEGER` | `delinq_2yrs` | Number of 30+ days past-due incidences in the borrower's credit file over the past 2 years. |
| `earliest_cr_line` | `DATE` | `earliest_cr_line` | Month the borrower's earliest reported credit line was opened (century-pivot corrected for pre-1969 dates). |
| `credit_history_years` | `FLOAT` | Derived | Years between `earliest_cr_line` and `issue_date`. |
| `inq_last_6mths` | `INTEGER` | `inq_last_6mths` | Number of hard credit inquiries in the past 6 months (excluding auto/mortgage). |
| `mths_since_last_delinq` | `FLOAT` | `mths_since_last_delinq` | Months since borrower's last delinquency (`NULL` when never delinquent — `64.66%` missing by design). |
| `mths_since_last_record` | `FLOAT` | `mths_since_last_record` | Months since last public record (`NULL` when no public record — `92.99%` missing by design). |
| `open_acc` | `INTEGER` | `open_acc` | Number of open credit lines in the borrower's credit file. |
| `pub_rec` | `INTEGER` | `pub_rec` | Number of derogatory public records. |
| `pub_rec_bankruptcies` | `INTEGER` | `pub_rec_bankruptcies` | Number of public record bankruptcies (`0` imputed for `697` missing values, flagged in DQ audit). |
| `revol_bal` | `FLOAT` | `revol_bal` | Total credit revolving balance (USD). |
| `revol_util_pct` | `FLOAT` | `revol_util` | Revolving line utilization rate (%), stripped of `%` and median-imputed for `50` missing rows. |
| `total_acc` | `INTEGER` | `total_acc` | Total number of credit lines currently in the borrower's credit file. |

### E. Loan Status, Payments & Recoveries

| Column Name | Clean Type | Raw Source | Business Meaning |
|---|---|---|---|
| `loan_status` | `VARCHAR(30)` | `loan_status` | Standardized status: `Fully Paid`, `Charged Off`, or `Current`. |
| `is_default` | `INTEGER` | Derived | Binary default indicator (`1` = `Charged Off`, `0` = `Fully Paid` or `Current`). |
| `is_resolved` | `INTEGER` | Derived | Binary completion indicator (`1` = `Fully Paid` or `Charged Off`, `0` = `Current`). |
| `out_prncp` | `FLOAT` | `out_prncp` | Remaining outstanding principal (non-zero primarily for `Current` loans). |
| `total_pymnt` | `FLOAT` | `total_pymnt` | Payments received to date for total amount funded (USD). |
| `total_rec_prncp` | `FLOAT` | `total_rec_prncp` | Principal received to date (USD). |
| `total_rec_int` | `FLOAT` | `total_rec_int` | Interest received to date (USD). |
| `total_rec_late_fee` | `FLOAT` | `total_rec_late_fee` | Late fees received to date (USD). |
| `recoveries` | `FLOAT` | `recoveries` | Post-charge-off gross recovery amount (USD). |
| `collection_recovery_fee` | `FLOAT` | `collection_recovery_fee` | Post-charge-off collection fee (USD). |
| `last_pymnt_date` | `DATE` | `last_pymnt_d` | Last month a payment was received (`71` missing rows preserved as `NULL`). |
| `last_pymnt_amnt` | `FLOAT` | `last_pymnt_amnt` | Last total payment amount received (USD). |
| `last_credit_pull_date` | `DATE` | `last_credit_pull_d` | Most recent month Lending Club pulled credit for this loan (`2` missing rows preserved as `NULL`). |

### F. Analytical Features, Outlier Flags & Risk Bands

| Column Name | Clean Type | Formula / Rule | Business Meaning |
|---|---|---|---|
| `loan_to_income_ratio` | `FLOAT` | `ROUND(loan_amnt / annual_inc, 4)` | Loan principal relative to annual income (`0.00`–`0.83`). |
| `installment_to_monthly_inc` | `FLOAT` | `ROUND(installment / (annual_inc / 12), 4)` | Monthly loan payment burden as a share of gross monthly income. |
| `income_band` | `VARCHAR(30)` | `<30K`, `30K–60K`, `60K–90K`, `90K–120K`, `120K+` | Standardized 5-tier borrower income bracket. |
| `income_band_order` | `INTEGER` | `1` to `5` | Deterministic sort order for SQL and Power BI. |
| `loan_amount_band` | `VARCHAR(35)` | `<=5K`, `5K–10K`, `10K–20K`, `20K–29.25K`, `>29.25K` | 5-tier loan size bracket aligned with IQR upper bound (`$29,250`). |
| `loan_amount_band_order` | `INTEGER` | `1` to `5` | Deterministic sort order for SQL and Power BI. |
| `is_extreme_loan_amnt` | `INTEGER` | `1` if `loan_amnt > 29250` (`Q3 + 1.5*IQR`) else `0` | Flags upper-IQR extreme loan amounts (`1,230` rows). |
| `is_income_outlier` | `INTEGER` | `1` if `annual_inc > 145144` (`Q3 + 1.5*IQR`) else `0` | Flags upper-IQR extreme annual income records (`1,843` rows). |
| `risk_score` | `INTEGER` | Composite points scorecard (`5`–`110`) | Deterministic underwriting risk score from grade, term, DTI, LTI, and bureau history. |
| `risk_band` | `VARCHAR(25)` | `1 - Low Risk` (`<=20`), `2 - Moderate Risk` (`21–40`), `3 - High Risk` (`41–60`), `4 - Critical Risk` (`>=61`) | Standardized 4-tier credit risk classification. |
| `risk_band_order` | `INTEGER` | `1` to `4` | Deterministic sort order for SQL and Power BI. |
