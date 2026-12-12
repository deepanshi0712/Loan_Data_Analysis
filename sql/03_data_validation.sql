-- =============================================================================
-- 03_data_validation.sql
-- Post-Load Data Integrity, Domain, and Consistency Validation (Oracle SQL)
-- =============================================================================

-- 1. Table Row Counts (Expected: 7 grades, 14 purposes, 39,717 borrowers, 39,717 loans)
SELECT 'DIM_GRADE'     AS table_name, COUNT(*) AS actual_rows FROM dim_grade
UNION ALL
SELECT 'DIM_PURPOSE'   AS table_name, COUNT(*) AS actual_rows FROM dim_purpose
UNION ALL
SELECT 'DIM_BORROWERS' AS table_name, COUNT(*) AS actual_rows FROM dim_borrowers
UNION ALL
SELECT 'FACT_LOANS'    AS table_name, COUNT(*) AS actual_rows FROM fact_loans;

-- 2. Primary Key Uniqueness Check (Expected: 0 duplicate keys)
SELECT 'FACT_LOANS PK DUPLICATES' AS check_name, COUNT(*) AS violation_count
FROM (SELECT loan_id FROM fact_loans GROUP BY loan_id HAVING COUNT(*) > 1)
UNION ALL
SELECT 'DIM_BORROWERS PK DUPLICATES' AS check_name, COUNT(*) AS violation_count
FROM (SELECT member_id FROM dim_borrowers GROUP BY member_id HAVING COUNT(*) > 1);

-- 3. Referential Integrity / Orphan FK Check (Expected: 0 orphans)
SELECT 'ORPHAN MEMBER_ID' AS check_name, COUNT(*) AS orphan_count
FROM fact_loans f LEFT JOIN dim_borrowers b ON f.member_id = b.member_id
WHERE b.member_id IS NULL
UNION ALL
SELECT 'ORPHAN GRADE' AS check_name, COUNT(*) AS orphan_count
FROM fact_loans f LEFT JOIN dim_grade g ON f.grade = g.grade
WHERE g.grade IS NULL
UNION ALL
SELECT 'ORPHAN PURPOSE_ID' AS check_name, COUNT(*) AS orphan_count
FROM fact_loans f LEFT JOIN dim_purpose p ON f.purpose_id = p.purpose_id
WHERE p.purpose_id IS NULL;

-- 4. Null / Invalid Range Checks on Critical Business Fields (Expected: 0 violations)
SELECT
    SUM(CASE WHEN f.loan_amnt IS NULL OR f.loan_amnt <= 0 THEN 1 ELSE 0 END) AS bad_loan_amnt,
    SUM(CASE WHEN b.annual_inc IS NULL OR b.annual_inc <= 0 THEN 1 ELSE 0 END) AS bad_annual_inc,
    SUM(CASE WHEN f.int_rate_pct IS NULL OR f.int_rate_pct <= 0 THEN 1 ELSE 0 END) AS bad_int_rate,
    SUM(CASE WHEN f.loan_status NOT IN ('Fully Paid','Charged Off','Current') THEN 1 ELSE 0 END) AS bad_status,
    SUM(CASE WHEN f.loan_status = 'Charged Off' AND f.is_default != 1 THEN 1 ELSE 0 END) AS bad_default_flag,
    SUM(CASE WHEN f.loan_status != 'Charged Off' AND f.is_default != 0 THEN 1 ELSE 0 END) AS bad_non_default_flag
FROM fact_loans f
JOIN dim_borrowers b ON f.member_id = b.member_id;

-- 5. Verify SQL-Computed Risk Score & Risk Band Matches Python Output 100%
WITH sql_risk AS (
    SELECT
        f.loan_id,
        f.risk_score AS loaded_risk_score,
        f.risk_band  AS loaded_risk_band,
        (
            g.grade_risk_points
            + CASE WHEN f.term_months = 60 THEN 10 ELSE 0 END
            + CASE WHEN b.dti >= 20 THEN 10 WHEN b.dti >= 10 THEN 5 ELSE 0 END
            + CASE WHEN ROUND(f.loan_amnt / b.annual_inc, 4) >= 0.30 THEN 10
                   WHEN ROUND(f.loan_amnt / b.annual_inc, 4) >= 0.15 THEN 5 ELSE 0 END
            + CASE WHEN b.inq_last_6mths >= 2 THEN 5 ELSE 0 END
            + CASE WHEN b.delinq_2yrs >= 1 THEN 5 ELSE 0 END
            + CASE WHEN b.pub_rec_bankruptcies >= 1 THEN 5 ELSE 0 END
        ) AS sql_recomputed_score
    FROM fact_loans f
    JOIN dim_borrowers b ON f.member_id = b.member_id
    JOIN dim_grade g     ON f.grade = g.grade
)
SELECT
    COUNT(*) AS total_checked,
    SUM(CASE WHEN loaded_risk_score != sql_recomputed_score THEN 1 ELSE 0 END) AS score_mismatches,
    SUM(CASE WHEN loaded_risk_band != (
        CASE
            WHEN sql_recomputed_score <= 20 THEN '1 - Low Risk'
            WHEN sql_recomputed_score <= 40 THEN '2 - Moderate Risk'
            WHEN sql_recomputed_score <= 60 THEN '3 - High Risk'
            ELSE '4 - Critical Risk'
        END
    ) THEN 1 ELSE 0 END) AS band_mismatches
FROM sql_risk;
