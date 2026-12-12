-- =============================================================================
-- 01_ddl_schema.sql
-- Oracle Database DDL: Star-Schema Tables, Constraints, and Indexes
-- Project: Loan Default Analysis and Risk Dashboard
-- =============================================================================

-- Optional: Clean drop in reverse FK dependency order for idempotent re-runs
BEGIN
    EXECUTE IMMEDIATE 'DROP VIEW vw_pbi_loan_risk_detail';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE fact_loans CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE dim_borrowers CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE dim_purpose CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE dim_grade CASCADE CONSTRAINTS PURGE';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- -----------------------------------------------------------------------------
-- 1. Dimension Table: DIM_GRADE
-- -----------------------------------------------------------------------------
CREATE TABLE dim_grade (
    grade              VARCHAR2(2)   NOT NULL,
    grade_order        NUMBER(2)     NOT NULL,
    grade_risk_points  NUMBER(3)     NOT NULL,
    grade_description  VARCHAR2(60)  NOT NULL,
    CONSTRAINT pk_dim_grade PRIMARY KEY (grade),
    CONSTRAINT chk_dim_grade_code CHECK (grade IN ('A','B','C','D','E','F','G'))
);

COMMENT ON TABLE dim_grade IS 'Lending Club credit risk grades (A=lowest risk, G=highest risk).';

-- -----------------------------------------------------------------------------
-- 2. Dimension Table: DIM_PURPOSE
-- -----------------------------------------------------------------------------
CREATE TABLE dim_purpose (
    purpose_id     NUMBER(4)     NOT NULL,
    purpose        VARCHAR2(40)  NOT NULL,
    purpose_label  VARCHAR2(50)  NOT NULL,
    CONSTRAINT pk_dim_purpose PRIMARY KEY (purpose_id),
    CONSTRAINT uq_dim_purpose_code UNIQUE (purpose)
);

COMMENT ON TABLE dim_purpose IS 'Standardized borrower loan purpose categories.';

-- -----------------------------------------------------------------------------
-- 3. Dimension Table: DIM_BORROWERS
-- -----------------------------------------------------------------------------
CREATE TABLE dim_borrowers (
    member_id               NUMBER(12)     NOT NULL,
    annual_inc              NUMBER(14, 2)  NOT NULL,
    annual_inc_capped       NUMBER(14, 2)  NOT NULL,
    income_band_order       NUMBER(2)      NOT NULL,
    income_band             VARCHAR2(30)   NOT NULL,
    is_income_outlier       NUMBER(1)      NOT NULL,
    emp_title               VARCHAR2(160)  NOT NULL,
    emp_length              VARCHAR2(20)   NOT NULL,
    emp_length_years        NUMBER(4, 1),
    home_ownership          VARCHAR2(20)   NOT NULL,
    verification_status     VARCHAR2(30)   NOT NULL,
    zip_code                VARCHAR2(10)   NOT NULL,
    addr_state              VARCHAR2(2)    NOT NULL,
    dti                     NUMBER(6, 2)   NOT NULL,
    delinq_2yrs             NUMBER(4)      NOT NULL,
    earliest_cr_line_date   DATE           NOT NULL,
    inq_last_6mths          NUMBER(4)      NOT NULL,
    open_acc                NUMBER(4)      NOT NULL,
    pub_rec                 NUMBER(4)      NOT NULL,
    pub_rec_bankruptcies    NUMBER(4)      NOT NULL,
    revol_bal               NUMBER(14, 2)  NOT NULL,
    revol_util_pct          NUMBER(6, 2)   NOT NULL,
    total_acc               NUMBER(4)      NOT NULL,
    CONSTRAINT pk_dim_borrowers PRIMARY KEY (member_id),
    CONSTRAINT chk_borrower_income CHECK (annual_inc > 0),
    CONSTRAINT chk_borrower_inc_outlier CHECK (is_income_outlier IN (0, 1)),
    CONSTRAINT chk_borrower_home CHECK (home_ownership IN ('RENT','MORTGAGE','OWN','OTHER'))
);

COMMENT ON TABLE dim_borrowers IS 'Borrower financial profile, income band, and bureau credit history.';

-- -----------------------------------------------------------------------------
-- 4. Fact Table: FACT_LOANS
-- -----------------------------------------------------------------------------
CREATE TABLE fact_loans (
    loan_id                     NUMBER(12)     NOT NULL,
    member_id                   NUMBER(12)     NOT NULL,
    grade                       VARCHAR2(2)    NOT NULL,
    purpose_id                  NUMBER(4)      NOT NULL,
    sub_grade                   VARCHAR2(4)    NOT NULL,
    issue_date                  DATE           NOT NULL,
    issue_year                  NUMBER(4)      NOT NULL,
    issue_month                 NUMBER(2)      NOT NULL,
    loan_amnt                   NUMBER(12, 2)  NOT NULL,
    funded_amnt                 NUMBER(12, 2)  NOT NULL,
    funded_amnt_inv             NUMBER(12, 2)  NOT NULL,
    term_months                 NUMBER(3)      NOT NULL,
    int_rate_pct                NUMBER(6, 3)   NOT NULL,
    installment                 NUMBER(10, 2)  NOT NULL,
    loan_title                  VARCHAR2(220)  NOT NULL,
    credit_history_years        NUMBER(6, 2)   NOT NULL,
    loan_status                 VARCHAR2(30)   NOT NULL,
    is_default                  NUMBER(1)      NOT NULL,
    is_resolved                 NUMBER(1)      NOT NULL,
    out_prncp                   NUMBER(12, 2)  NOT NULL,
    total_pymnt                 NUMBER(14, 2)  NOT NULL,
    total_rec_prncp             NUMBER(14, 2)  NOT NULL,
    total_rec_int               NUMBER(14, 2)  NOT NULL,
    total_rec_late_fee          NUMBER(12, 2)  NOT NULL,
    recoveries                  NUMBER(14, 2)  NOT NULL,
    collection_recovery_fee     NUMBER(14, 2)  NOT NULL,
    last_pymnt_date             DATE,
    last_pymnt_amnt             NUMBER(12, 2)  NOT NULL,
    last_credit_pull_date       DATE,
    loan_to_income_ratio        NUMBER(8, 4)   NOT NULL,
    installment_to_monthly_inc  NUMBER(8, 4)   NOT NULL,
    loan_amount_band_order      NUMBER(2)      NOT NULL,
    loan_amount_band            VARCHAR2(35)   NOT NULL,
    is_extreme_loan_amnt        NUMBER(1)      NOT NULL,
    risk_score                  NUMBER(4)      NOT NULL,
    risk_band_order             NUMBER(2)      NOT NULL,
    risk_band                   VARCHAR2(25)   NOT NULL,
    CONSTRAINT pk_fact_loans PRIMARY KEY (loan_id),
    CONSTRAINT fk_fact_loans_member FOREIGN KEY (member_id) REFERENCES dim_borrowers (member_id),
    CONSTRAINT fk_fact_loans_grade FOREIGN KEY (grade) REFERENCES dim_grade (grade),
    CONSTRAINT fk_fact_loans_purpose FOREIGN KEY (purpose_id) REFERENCES dim_purpose (purpose_id),
    CONSTRAINT chk_fact_loan_amnt CHECK (loan_amnt > 0),
    CONSTRAINT chk_fact_term CHECK (term_months IN (36, 60)),
    CONSTRAINT chk_fact_status CHECK (loan_status IN ('Fully Paid','Charged Off','Current')),
    CONSTRAINT chk_fact_is_default CHECK (is_default IN (0, 1)),
    CONSTRAINT chk_fact_is_resolved CHECK (is_resolved IN (0, 1)),
    CONSTRAINT chk_fact_extreme_amnt CHECK (is_extreme_loan_amnt IN (0, 1))
);

COMMENT ON TABLE fact_loans IS 'Issued loan fact table (1 row per loan) with default flags and composite risk scores.';

-- Indexes for analytical queries and Power BI joins
CREATE INDEX idx_fact_loans_grade     ON fact_loans (grade, sub_grade);
CREATE INDEX idx_fact_loans_purpose   ON fact_loans (purpose_id);
CREATE INDEX idx_fact_loans_status    ON fact_loans (loan_status, is_default, is_resolved);
CREATE INDEX idx_fact_loans_risk      ON fact_loans (risk_band_order, risk_band);
CREATE INDEX idx_fact_loans_issue_dt  ON fact_loans (issue_year, issue_month);
CREATE INDEX idx_dim_borrowers_income ON dim_borrowers (income_band_order, income_band);
CREATE INDEX idx_dim_borrowers_state  ON dim_borrowers (addr_state);
