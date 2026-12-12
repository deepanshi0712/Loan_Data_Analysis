-- =============================================================================
-- 05_powerbi_views.sql
-- Oracle Reporting Views for Power BI Dashboard Consumption
-- =============================================================================

-- 1. Primary Denormalized Reporting View (Fact + Borrower + Grade + Purpose)
CREATE OR REPLACE VIEW vw_pbi_loan_risk_detail AS
SELECT
    f.loan_id,
    f.member_id,
    f.issue_date,
    f.issue_year,
    f.issue_month,
    f.grade,
    g.grade_order,
    g.grade_description,
    f.sub_grade,
    p.purpose,
    p.purpose_label,
    f.term_months,
    f.loan_amnt,
    f.funded_amnt,
    f.int_rate_pct,
    f.installment,
    f.loan_status,
    f.is_default,
    f.is_resolved,
    CASE WHEN f.is_default = 1 THEN 'Defaulted' ELSE 'Non-Default' END AS default_category,
    CASE WHEN f.is_resolved = 1 THEN 'Resolved' ELSE 'Active (Current)' END AS lifecycle_stage,
    f.total_pymnt,
    f.total_rec_prncp,
    f.total_rec_int,
    f.recoveries,
    f.loan_to_income_ratio,
    f.installment_to_monthly_inc,
    f.loan_amount_band_order,
    f.loan_amount_band,
    f.is_extreme_loan_amnt,
    f.risk_score,
    f.risk_band_order,
    f.risk_band,
    b.annual_inc,
    b.annual_inc_capped,
    b.income_band_order,
    b.income_band,
    b.is_income_outlier,
    b.emp_length,
    b.emp_length_years,
    b.home_ownership,
    b.verification_status,
    b.addr_state,
    b.dti,
    b.delinq_2yrs,
    b.inq_last_6mths,
    b.pub_rec_bankruptcies,
    b.revol_util_pct,
    f.credit_history_years
FROM fact_loans f
JOIN dim_borrowers b ON f.member_id = b.member_id
JOIN dim_grade g     ON f.grade = g.grade
JOIN dim_purpose p   ON f.purpose_id = p.purpose_id;

-- 2. Executive KPI Summary View
CREATE OR REPLACE VIEW vw_pbi_kpi_summary AS
SELECT
    COUNT(*)                                                          AS total_loan_applications,
    SUM(is_resolved)                                                  AS resolved_loans,
    SUM(CASE WHEN is_resolved = 0 THEN 1 ELSE 0 END)                  AS current_active_loans,
    ROUND(SUM(loan_amnt), 2)                                          AS total_loan_amount,
    ROUND(SUM(funded_amnt), 2)                                        AS total_funded_amount,
    ROUND(AVG(loan_amnt), 2)                                          AS avg_loan_amount,
    SUM(is_default)                                                   AS total_defaulted_loans,
    ROUND(SUM(CASE WHEN is_default = 1 THEN loan_amnt ELSE 0 END), 2) AS defaulted_loan_amount,
    ROUND(SUM(is_default) * 100.0 / COUNT(*), 4)                      AS overall_default_rate_pct,
    ROUND(SUM(is_default) * 100.0 / NULLIF(SUM(is_resolved), 0), 4)   AS resolved_default_rate_pct
FROM fact_loans;

-- 3. Pre-Aggregated Summary Views (Optional for Summary Cards / Validation)
CREATE OR REPLACE VIEW vw_pbi_grade_summary AS
SELECT
    g.grade,
    g.grade_order,
    g.grade_description,
    COUNT(*)                                                           AS total_loans,
    SUM(f.is_resolved)                                                 AS resolved_loans,
    SUM(f.is_default)                                                  AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
    ROUND(AVG(f.int_rate_pct), 2)                                      AS avg_int_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
FROM fact_loans f
JOIN dim_grade g ON f.grade = g.grade
GROUP BY g.grade, g.grade_order, g.grade_description;

CREATE OR REPLACE VIEW vw_pbi_income_band_summary AS
SELECT
    b.income_band_order,
    b.income_band,
    COUNT(*)                                                           AS total_loans,
    SUM(f.is_resolved)                                                 AS resolved_loans,
    SUM(f.is_default)                                                  AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
FROM fact_loans f
JOIN dim_borrowers b ON f.member_id = b.member_id
GROUP BY b.income_band_order, b.income_band;

CREATE OR REPLACE VIEW vw_pbi_purpose_summary AS
SELECT
    p.purpose,
    p.purpose_label,
    COUNT(*)                                                           AS total_loans,
    SUM(f.is_resolved)                                                 AS resolved_loans,
    SUM(f.is_default)                                                  AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
FROM fact_loans f
JOIN dim_purpose p ON f.purpose_id = p.purpose_id
GROUP BY p.purpose, p.purpose_label;

CREATE OR REPLACE VIEW vw_pbi_risk_band_summary AS
SELECT
    f.risk_band_order,
    f.risk_band,
    COUNT(*)                                                           AS total_loans,
    SUM(f.is_resolved)                                                 AS resolved_loans,
    SUM(f.is_default)                                                  AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
    ROUND(AVG(f.int_rate_pct), 2)                                      AS avg_int_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
FROM fact_loans f
GROUP BY f.risk_band_order, f.risk_band;
