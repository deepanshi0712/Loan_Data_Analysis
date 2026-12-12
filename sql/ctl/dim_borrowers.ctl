OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
CHARACTERSET UTF8
INFILE 'data/processed/oracle_tables/dim_borrowers.csv'
BADFILE 'sql/ctl/dim_borrowers.bad'
DISCARDFILE 'sql/ctl/dim_borrowers.dsc'
TRUNCATE INTO TABLE dim_borrowers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
    member_id,
    annual_inc,
    annual_inc_capped,
    income_band_order,
    income_band,
    is_income_outlier,
    emp_title CHAR(160),
    emp_length,
    emp_length_years,
    home_ownership,
    verification_status,
    zip_code,
    addr_state,
    dti,
    delinq_2yrs,
    earliest_cr_line_date DATE "YYYY-MM-DD",
    inq_last_6mths,
    open_acc,
    pub_rec,
    pub_rec_bankruptcies,
    revol_bal,
    revol_util_pct,
    total_acc
)
