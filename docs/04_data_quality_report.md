# 4. Data Quality Report

## Executive Summary

- **Raw Input (`data/raw/loan.csv`):** `39,717` rows × `111` columns
- **Clean Output (`data/processed/loans_clean.csv`):** `39,717` rows × `62` columns
- **Row Retention:** `100.00%` (`39,717` / `39,717` rows preserved; zero records silently dropped so portfolio totals reconcile completely across Python, Oracle SQL, and Power BI)
- **Columns Removed (`65`):**
  - `54` columns with `100%` missing values
  - `9` zero-variance constant columns
  - `2` free-text/URL columns (`url`, `desc`) excluded from relational tables

---

## Detailed Quality Checks & Remediation

### 1. Missing Income Values & Income Outliers
- **Missing `annual_inc` count:** `0` (`0.00%` missing)
- **Non-positive `annual_inc` (`<= 0`):** `0` (minimum observed income is `$4,000.00`)
- **Outlier Investigation (Tukey IQR Fence):**
  - `Q1 = $40,404.00`, `Q3 = $82,300.00`, `IQR = $41,896.00`
  - Upper Fence (`Q3 + 1.5 × IQR`): **`$145,144.00`**
  - **`1,843`** borrowers exceed `$145,144.00`, reaching up to `$6,000,000.00`.
- **Treatment:** Preserved raw `annual_inc` for exact income-band classification (`$120K+`), added `is_income_outlier` flag, and created `annual_inc_capped` (winsorized at the 99th percentile `$234,999.36`) for outlier-resistant modeling.

### 2. Extreme Loan Amounts Investigation
- **Loan Amount Range:** `$500.00` to `$35,000.00` (`mean = $11,219.44`, `median = $10,000.00`)
- **Tukey IQR Fence:** `Q1 = $5,500.00`, `Q3 = $15,000.00`, `IQR = $9,500.00`, Upper Fence = **`$29,250.00`**
- **Extreme Loans (`loan_amnt > $29,250`):** **`1,230`** loans (`3.10%` of portfolio)
- **Risk Impact of Extreme Loan Amounts:**
  - Standard Loans (`<= $29,250`): `38,487` loans | `5,374` defaults | **`13.96%`** default rate | Avg loan `$10,521.75`
  - Extreme Loans (`> $29,250`): `1,230` loans | `253` defaults | **`20.57%`** default rate | Avg loan `$33,050.45`
  - **Finding:** Extreme/jumbo loans carry a substantially higher default rate (`20.57%` vs `13.96%`) and warrant dedicated tracking rather than deletion.

### 3. Loan Status Code Validation
- **Raw Distinct Statuses (`loan_status`):** `{'Fully Paid': 32950, 'Charged Off': 5627, 'Current': 1140}`
- **Standardization:** Trimmed whitespace, normalized casing, validated against domain `['Charged Off', 'Current', 'Fully Paid']` (`0` unmapped records).
- **Derived Flags:** `is_default = 1` strictly for `Charged Off` (`5,627` loans); `is_resolved = 1` for `Fully Paid` + `Charged Off` (`38,577` loans).

### 4. Duplicate Records Check
- **Exact Row Duplicates:** `0`
- **Duplicate `loan_id` (`id`):** `0`
- **Duplicate `member_id`:** `0`
- **Near-Duplicate Fingerprints** (`loan_amnt`, `annual_inc`, `issue_d`, `addr_state`, `zip_code`, `earliest_cr_line`, `purpose`): `2` rows sharing identical profile tuples (verified unique `loan_id` and `member_id` — kept as distinct loans).

### 5. Data Types, Date Century-Pivot & Categorical Hygiene
- **`term` → `term_months`:** Stripped leading space from `' 36 months'` / `' 60 months'` and cast to integer (`36`, `60`).
- **`int_rate` → `int_rate_pct`:** Stripped `%` character and cast to numeric float.
- **`revol_util` → `revol_util_pct`:** Stripped `%`, cast to float, and imputed `50` missing values with median `49.3%`.
- **`home_ownership`:** Consolidated `3` `'NONE'` records into `'OTHER'` so categories remain clean (`RENT`, `MORTGAGE`, `OWN`, `OTHER`).
- **`earliest_cr_line` Century-Pivot Fix:** Fixed **`90`** pre-1969 credit line dates (e.g., `Sep-68`, `Sep-62`) that standard `%b-%y` parsing wrapped into `2062`–`2068` instead of `1962`–`1968`.
- **Missing Descriptive/Bureau Attributes Handled:**
  - `emp_title`: `2,459` missing → `'Not Provided'`
  - `emp_length`: `1,075` missing → `'Unknown'`
  - `pub_rec_bankruptcies`: `697` missing → `0`
  - `title`: `11` missing → `'Unknown'`
