-- =============================================================================
-- 06_reconciliation.sql
-- Cross-Tool Reconciliation Query Suite (Oracle SQL vs Python vs Power BI)
-- =============================================================================

-- A. Portfolio-Level KPIs (Matches python_reconciliation_metrics.json -> kpis)
SELECT
    total_loan_applications,
    resolved_loans,
    current_active_loans,
    total_loan_amount,
    total_funded_amount,
    avg_loan_amount,
    total_defaulted_loans,
    defaulted_loan_amount,
    overall_default_rate_pct,
    resolved_default_rate_pct
FROM vw_pbi_kpi_summary;

-- B. Grade Reconciliation
SELECT
    grade,
    total_loans,
    resolved_loans,
    defaulted_loans,
    total_loan_amnt,
    avg_loan_amnt,
    avg_int_rate_pct,
    portfolio_default_rate_pct,
    resolved_default_rate_pct
FROM vw_pbi_grade_summary
ORDER BY grade_order;

-- C. Income Band Reconciliation
SELECT
    income_band,
    total_loans,
    resolved_loans,
    defaulted_loans,
    total_loan_amnt,
    avg_loan_amnt,
    portfolio_default_rate_pct,
    resolved_default_rate_pct
FROM vw_pbi_income_band_summary
ORDER BY income_band_order;

-- D. Purpose Reconciliation
SELECT
    purpose,
    total_loans,
    resolved_loans,
    defaulted_loans,
    total_loan_amnt,
    avg_loan_amnt,
    portfolio_default_rate_pct,
    resolved_default_rate_pct
FROM vw_pbi_purpose_summary
ORDER BY total_loans DESC;

-- E. Risk Band Reconciliation
SELECT
    risk_band,
    total_loans,
    resolved_loans,
    defaulted_loans,
    total_loan_amnt,
    avg_loan_amnt,
    avg_int_rate_pct,
    portfolio_default_rate_pct,
    resolved_default_rate_pct
FROM vw_pbi_risk_band_summary
ORDER BY risk_band_order;
