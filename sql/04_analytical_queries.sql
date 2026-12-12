-- =============================================================================
-- 04_analytical_queries.sql
-- Oracle Analytical SQL Queries for Loan Default & Credit Risk Analysis
-- =============================================================================

-- 1. Executive Portfolio KPI Summary
SELECT
    COUNT(*)                                                               AS total_loan_applications,
    SUM(is_resolved)                                                       AS resolved_loans,
    SUM(CASE WHEN is_resolved = 0 THEN 1 ELSE 0 END)                       AS current_active_loans,
    ROUND(SUM(loan_amnt), 2)                                               AS total_loan_amount,
    ROUND(SUM(funded_amnt), 2)                                             AS total_funded_amount,
    ROUND(AVG(loan_amnt), 2)                                               AS avg_loan_amount,
    SUM(is_default)                                                        AS total_defaulted_loans,
    ROUND(SUM(CASE WHEN is_default = 1 THEN loan_amnt ELSE 0 END), 2)      AS defaulted_loan_amount,
    ROUND(SUM(is_default) * 100.0 / COUNT(*), 4)                           AS overall_default_rate_pct,
    ROUND(SUM(is_default) * 100.0 / NULLIF(SUM(is_resolved), 0), 4)        AS resolved_default_rate_pct,
    ROUND(AVG(int_rate_pct), 2)                                            AS avg_interest_rate_pct
FROM fact_loans;

-- 2. Default Rate Analysis by Loan Grade (with Portfolio Exposure Share)
SELECT
    g.grade,
    g.grade_description,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_resolved)                                                     AS resolved_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                             AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                             AS avg_loan_amnt,
    ROUND(AVG(f.int_rate_pct), 2)                                          AS avg_int_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2)    AS resolved_default_rate_pct,
    ROUND(SUM(f.loan_amnt) * 100.0 / SUM(SUM(f.loan_amnt)) OVER (), 2)     AS pct_of_portfolio_exposure
FROM fact_loans f
JOIN dim_grade g ON f.grade = g.grade
GROUP BY g.grade, g.grade_order, g.grade_description
ORDER BY g.grade_order;

-- 3. Default Rate Analysis by Borrower Income Band
SELECT
    b.income_band_order,
    b.income_band,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_resolved)                                                     AS resolved_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                             AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                             AS avg_loan_amnt,
    ROUND(AVG(b.dti), 2)                                                   AS avg_dti,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2)    AS resolved_default_rate_pct
FROM fact_loans f
JOIN dim_borrowers b ON f.member_id = b.member_id
GROUP BY b.income_band_order, b.income_band
ORDER BY b.income_band_order;

-- 4. Default Rate Analysis by Loan Purpose (Ranked by Default Rate)
SELECT
    p.purpose,
    p.purpose_label,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_resolved)                                                     AS resolved_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                             AS total_loan_amnt,
    ROUND(AVG(f.loan_amnt), 2)                                             AS avg_loan_amnt,
    ROUND(AVG(f.int_rate_pct), 2)                                          AS avg_int_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2)    AS resolved_default_rate_pct,
    RANK() OVER (ORDER BY SUM(f.is_default) * 1.0 / COUNT(*) DESC)         AS default_rate_rank
FROM fact_loans f
JOIN dim_purpose p ON f.purpose_id = p.purpose_id
GROUP BY p.purpose, p.purpose_label
ORDER BY portfolio_default_rate_pct DESC;

-- 5. Risk-Band Classification Query (Dynamic SQL Computation & Aggregation)
WITH scored_loans AS (
    SELECT
        f.loan_id,
        f.loan_amnt,
        f.int_rate_pct,
        f.is_default,
        f.is_resolved,
        (
            g.grade_risk_points
            + CASE WHEN f.term_months = 60 THEN 10 ELSE 0 END
            + CASE WHEN b.dti >= 20 THEN 10 WHEN b.dti >= 10 THEN 5 ELSE 0 END
            + CASE WHEN ROUND(f.loan_amnt / b.annual_inc, 4) >= 0.30 THEN 10
                   WHEN ROUND(f.loan_amnt / b.annual_inc, 4) >= 0.15 THEN 5 ELSE 0 END
            + CASE WHEN b.inq_last_6mths >= 2 THEN 5 ELSE 0 END
            + CASE WHEN b.delinq_2yrs >= 1 THEN 5 ELSE 0 END
            + CASE WHEN b.pub_rec_bankruptcies >= 1 THEN 5 ELSE 0 END
        ) AS computed_risk_score
    FROM fact_loans f
    JOIN dim_borrowers b ON f.member_id = b.member_id
    JOIN dim_grade g     ON f.grade = g.grade
),
tiered_loans AS (
    SELECT
        loan_id,
        loan_amnt,
        int_rate_pct,
        is_default,
        is_resolved,
        computed_risk_score,
        CASE
            WHEN computed_risk_score <= 20 THEN 1
            WHEN computed_risk_score <= 40 THEN 2
            WHEN computed_risk_score <= 60 THEN 3
            ELSE 4
        END AS risk_band_order,
        CASE
            WHEN computed_risk_score <= 20 THEN '1 - Low Risk'
            WHEN computed_risk_score <= 40 THEN '2 - Moderate Risk'
            WHEN computed_risk_score <= 60 THEN '3 - High Risk'
            ELSE '4 - Critical Risk'
        END AS risk_band
    FROM scored_loans
)
SELECT
    risk_band_order,
    risk_band,
    COUNT(*)                                                               AS total_loans,
    SUM(is_resolved)                                                       AS resolved_loans,
    SUM(is_default)                                                        AS defaulted_loans,
    ROUND(SUM(loan_amnt), 2)                                               AS total_loan_amnt,
    ROUND(AVG(loan_amnt), 2)                                               AS avg_loan_amnt,
    ROUND(AVG(int_rate_pct), 2)                                            AS avg_int_rate_pct,
    ROUND(SUM(is_default) * 100.0 / COUNT(*), 2)                           AS portfolio_default_rate_pct,
    ROUND(SUM(is_default) * 100.0 / NULLIF(SUM(is_resolved), 0), 2)        AS resolved_default_rate_pct
FROM tiered_loans
GROUP BY risk_band_order, risk_band
ORDER BY risk_band_order;

-- 6. Extreme Loan Amount (>$29,250 IQR Outlier) vs Standard Loan Risk
SELECT
    f.loan_amount_band_order,
    f.loan_amount_band,
    f.is_extreme_loan_amnt,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(AVG(f.loan_amnt), 2)                                             AS avg_loan_amnt,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct
FROM fact_loans f
GROUP BY f.loan_amount_band_order, f.loan_amount_band, f.is_extreme_loan_amnt
ORDER BY f.loan_amount_band_order;

-- 7. Loan Term (36 vs 60 Months) x Grade Default Matrix
SELECT
    f.grade,
    f.term_months,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(AVG(f.int_rate_pct), 2)                                          AS avg_int_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct
FROM fact_loans f
GROUP BY f.grade, f.term_months
ORDER BY f.grade, f.term_months;

-- 8. Origination Year Trend (2007 - 2011)
SELECT
    f.issue_year,
    COUNT(*)                                                               AS total_loans,
    SUM(f.is_default)                                                      AS defaulted_loans,
    ROUND(SUM(f.loan_amnt), 2)                                             AS total_loan_amnt,
    ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                         AS portfolio_default_rate_pct,
    ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2)    AS resolved_default_rate_pct
FROM fact_loans f
GROUP BY f.issue_year
ORDER BY f.issue_year;

-- 9. Top 10 States by Default Volume (Minimum 100 Issued Loans)
SELECT *
FROM (
    SELECT
        b.addr_state,
        COUNT(*)                                                           AS total_loans,
        SUM(f.is_default)                                                  AS defaulted_loans,
        ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
        ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct
    FROM fact_loans f
    JOIN dim_borrowers b ON f.member_id = b.member_id
    GROUP BY b.addr_state
    HAVING COUNT(*) >= 100
    ORDER BY defaulted_loans DESC
)
WHERE ROWNUM <= 10;
