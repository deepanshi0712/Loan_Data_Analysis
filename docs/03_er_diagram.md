# 3. Star-Schema Data Model & ER Diagram

The analytical database uses a **Star Schema** optimized for Oracle SQL analytics and Power BI star-schema modeling:

- **Fact Table (`FACT_LOANS`):** Grain = one row per issued loan (`loan_id`, `39,717` rows). Stores monetary exposures, interest rate, term, payment/recovery metrics, loan status flags (`is_default`, `is_resolved`), and derived risk metrics (`risk_score`, `risk_band`).
- **Dimension Tables:**
  - `DIM_BORROWERS` (`member_id`, `39,717` rows): Borrower income, income bands, employment tenure, home ownership, verification status, state/ZIP, and credit bureau history.
  - `DIM_GRADE` (`grade`, `7` rows): Lending Club credit grades (`A`–`G`), sort order, base risk points, and risk tier descriptions.
  - `DIM_PURPOSE` (`purpose_id`, `14` rows): Standardized loan purpose keys and Power BI display labels.

```mermaid
erDiagram
    DIM_BORROWERS ||--o{ FACT_LOANS : "member_id (1:N)"
    DIM_GRADE ||--o{ FACT_LOANS : "grade (1:N)"
    DIM_PURPOSE ||--o{ FACT_LOANS : "purpose_id (1:N)"

    DIM_BORROWERS {
        NUMBER member_id PK
        NUMBER annual_inc
        NUMBER annual_inc_capped
        NUMBER income_band_order
        VARCHAR2 income_band
        NUMBER is_income_outlier
        VARCHAR2 emp_title
        VARCHAR2 emp_length
        NUMBER emp_length_years
        VARCHAR2 home_ownership
        VARCHAR2 verification_status
        VARCHAR2 zip_code
        VARCHAR2 addr_state
        NUMBER dti
        NUMBER delinq_2yrs
        DATE earliest_cr_line_date
        NUMBER inq_last_6mths
        NUMBER open_acc
        NUMBER pub_rec
        NUMBER pub_rec_bankruptcies
        NUMBER revol_bal
        NUMBER revol_util_pct
        NUMBER total_acc
    }

    DIM_GRADE {
        VARCHAR2 grade PK
        NUMBER grade_order
        NUMBER grade_risk_points
        VARCHAR2 grade_description
    }

    DIM_PURPOSE {
        NUMBER purpose_id PK
        VARCHAR2 purpose
        VARCHAR2 purpose_label
    }

    FACT_LOANS {
        NUMBER loan_id PK
        NUMBER member_id FK
        VARCHAR2 grade FK
        NUMBER purpose_id FK
        VARCHAR2 sub_grade
        DATE issue_date
        NUMBER issue_year
        NUMBER issue_month
        NUMBER loan_amnt
        NUMBER funded_amnt
        NUMBER funded_amnt_inv
        NUMBER term_months
        NUMBER int_rate_pct
        NUMBER installment
        VARCHAR2 loan_title
        NUMBER credit_history_years
        VARCHAR2 loan_status
        NUMBER is_default
        NUMBER is_resolved
        NUMBER out_prncp
        NUMBER total_pymnt
        NUMBER total_rec_prncp
        NUMBER total_rec_int
        NUMBER total_rec_late_fee
        NUMBER recoveries
        NUMBER collection_recovery_fee
        DATE last_pymnt_date
        NUMBER last_pymnt_amnt
        DATE last_credit_pull_date
        NUMBER loan_to_income_ratio
        NUMBER installment_to_monthly_inc
        NUMBER loan_amount_band_order
        VARCHAR2 loan_amount_band
        NUMBER is_extreme_loan_amnt
        NUMBER risk_score
        NUMBER risk_band_order
        VARCHAR2 risk_band
    }
```
