-- =============================================================================
-- 02_load_data.sql
-- Oracle Data Loading Guide & Post-Load Verification
-- Project: Loan Default Analysis and Risk Dashboard
-- =============================================================================
-- Recommended Oracle Loading Workflow (SQL*Loader):
-- Run the following commands from the project root directory in order:
--
--   1) sqlldr userid=username/password@//localhost:1521/XEPDB1 control=sql/ctl/dim_grade.ctl     log=sql/ctl/dim_grade.log
--   2) sqlldr userid=username/password@//localhost:1521/XEPDB1 control=sql/ctl/dim_purpose.ctl   log=sql/ctl/dim_purpose.log
--   3) sqlldr userid=username/password@//localhost:1521/XEPDB1 control=sql/ctl/dim_borrowers.ctl log=sql/ctl/dim_borrowers.log
--   4) sqlldr userid=username/password@//localhost:1521/XEPDB1 control=sql/ctl/fact_loans.ctl    log=sql/ctl/fact_loans.log
--
-- Alternatively, use the automated Python loader `src/03_database_load_and_verify.py`
-- which supports both Oracle (`oracledb`) and local SQLite execution for verification.
-- =============================================================================

-- Gather optimizer statistics after bulk load
BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'DIM_GRADE');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'DIM_PURPOSE');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'DIM_BORROWERS');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'FACT_LOANS');
END;
/

-- Quick row count confirmation
SELECT 'DIM_GRADE'     AS table_name, COUNT(*) AS row_count FROM dim_grade
UNION ALL
SELECT 'DIM_PURPOSE'   AS table_name, COUNT(*) AS row_count FROM dim_purpose
UNION ALL
SELECT 'DIM_BORROWERS' AS table_name, COUNT(*) AS row_count FROM dim_borrowers
UNION ALL
SELECT 'FACT_LOANS'    AS table_name, COUNT(*) AS row_count FROM fact_loans;
