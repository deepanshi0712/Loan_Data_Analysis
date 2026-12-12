OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
CHARACTERSET UTF8
INFILE 'data/processed/oracle_tables/fact_loans.csv'
BADFILE 'sql/ctl/fact_loans.bad'
DISCARDFILE 'sql/ctl/fact_loans.dsc'
TRUNCATE INTO TABLE fact_loans
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    loan_id,
    member_id,
    grade,
    purpose_id,
    sub_grade,
    issue_date DATE "YYYY-MM-DD",
    issue_year,
    issue_month,
    loan_amnt,
    funded_amnt,
    funded_amnt_inv,
    term_months,
    int_rate_pct,
    installment,
    loan_title CHAR(220),
    credit_history_years,
    loan_status,
    is_default,
    is_resolved,
    out_prncp,
    total_pymnt,
    total_rec_prncp,
    total_rec_int,
    total_rec_late_fee,
    recoveries,
    collection_recovery_fee,
    last_pymnt_date DATE "YYYY-MM-DD",
    last_pymnt_amnt,
    last_credit_pull_date DATE "YYYY-MM-DD",
    loan_to_income_ratio,
    installment_to_monthly_inc,
    loan_amount_band_order,
    loan_amount_band,
    is_extreme_loan_amnt,
    risk_score,
    risk_band_order,
    risk_band
)
