"""
03_sql_execution_and_reconciliation.py
--------------------------------------
Phase 3, 4 & 6: Relational Warehouse Execution & Python-vs-SQL Reconciliation.

Loads the star-schema CSV tables into a local SQLite warehouse (`data/processed/loan_warehouse.db`)
mirroring the Oracle DDL (`sql/01_ddl_schema.sql`), runs validation checks including dynamic SQL
risk-score recomputation, executes analytical queries, and verifies 100% reconciliation against
Python metrics (`python_reconciliation_metrics.json`).

If `ORACLE_DSN`, `ORACLE_USER`, and `ORACLE_PASSWORD` environment variables are set and `oracledb`
is installed, the script can also run directly against Oracle Database (`--target oracle`).
"""

from __future__ import annotations

import argparse
import json
import os
import sqlite3
from pathlib import Path

import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parents[1]
ORACLE_TABLES_DIR = PROJECT_ROOT / "data" / "processed" / "oracle_tables"
SQLITE_DB_PATH = PROJECT_ROOT / "data" / "processed" / "loan_warehouse.db"
PYTHON_METRICS_PATH = PROJECT_ROOT / "data" / "processed" / "python_reconciliation_metrics.json"
SQL_METRICS_PATH = PROJECT_ROOT / "data" / "processed" / "sql_reconciliation_metrics.json"


def load_sqlite_warehouse(db_path: Path = SQLITE_DB_PATH) -> sqlite3.Connection:
    """Create and populate SQLite star-schema warehouse mirroring Oracle DDL."""
    if db_path.exists():
        db_path.unlink()

    conn = sqlite3.connect(db_path)
    conn.execute("PRAGMA foreign_keys = ON;")

    conn.executescript(
        """
        CREATE TABLE dim_grade (
            grade TEXT PRIMARY KEY,
            grade_order INTEGER NOT NULL,
            grade_risk_points INTEGER NOT NULL,
            grade_description TEXT NOT NULL
        );

        CREATE TABLE dim_purpose (
            purpose_id INTEGER PRIMARY KEY,
            purpose TEXT NOT NULL UNIQUE,
            purpose_label TEXT NOT NULL
        );

        CREATE TABLE dim_borrowers (
            member_id INTEGER PRIMARY KEY,
            annual_inc REAL NOT NULL,
            annual_inc_capped REAL NOT NULL,
            income_band_order INTEGER NOT NULL,
            income_band TEXT NOT NULL,
            is_income_outlier INTEGER NOT NULL,
            emp_title TEXT NOT NULL,
            emp_length TEXT NOT NULL,
            emp_length_years REAL,
            home_ownership TEXT NOT NULL,
            verification_status TEXT NOT NULL,
            zip_code TEXT NOT NULL,
            addr_state TEXT NOT NULL,
            dti REAL NOT NULL,
            delinq_2yrs INTEGER NOT NULL,
            earliest_cr_line_date TEXT NOT NULL,
            inq_last_6mths INTEGER NOT NULL,
            open_acc INTEGER NOT NULL,
            pub_rec INTEGER NOT NULL,
            pub_rec_bankruptcies INTEGER NOT NULL,
            revol_bal REAL NOT NULL,
            revol_util_pct REAL NOT NULL,
            total_acc INTEGER NOT NULL
        );

        CREATE TABLE fact_loans (
            loan_id INTEGER PRIMARY KEY,
            member_id INTEGER NOT NULL REFERENCES dim_borrowers(member_id),
            grade TEXT NOT NULL REFERENCES dim_grade(grade),
            purpose_id INTEGER NOT NULL REFERENCES dim_purpose(purpose_id),
            sub_grade TEXT NOT NULL,
            issue_date TEXT NOT NULL,
            issue_year INTEGER NOT NULL,
            issue_month INTEGER NOT NULL,
            loan_amnt REAL NOT NULL,
            funded_amnt REAL NOT NULL,
            funded_amnt_inv REAL NOT NULL,
            term_months INTEGER NOT NULL,
            int_rate_pct REAL NOT NULL,
            installment REAL NOT NULL,
            loan_title TEXT NOT NULL,
            credit_history_years REAL NOT NULL,
            loan_status TEXT NOT NULL,
            is_default INTEGER NOT NULL,
            is_resolved INTEGER NOT NULL,
            out_prncp REAL NOT NULL,
            total_pymnt REAL NOT NULL,
            total_rec_prncp REAL NOT NULL,
            total_rec_int REAL NOT NULL,
            total_rec_late_fee REAL NOT NULL,
            recoveries REAL NOT NULL,
            collection_recovery_fee REAL NOT NULL,
            last_pymnt_date TEXT,
            last_pymnt_amnt REAL NOT NULL,
            last_credit_pull_date TEXT,
            loan_to_income_ratio REAL NOT NULL,
            installment_to_monthly_inc REAL NOT NULL,
            loan_amount_band_order INTEGER NOT NULL,
            loan_amount_band TEXT NOT NULL,
            is_extreme_loan_amnt INTEGER NOT NULL,
            risk_score INTEGER NOT NULL,
            risk_band_order INTEGER NOT NULL,
            risk_band TEXT NOT NULL
        );
        """
    )

    for table in ["dim_grade", "dim_purpose", "dim_borrowers", "fact_loans"]:
        df = pd.read_csv(ORACLE_TABLES_DIR / f"{table}.csv")
        df.to_sql(table, conn, if_exists="append", index=False)

    conn.commit()
    return conn


def run_sql_validation_and_analytics(conn) -> dict:
    """Execute SQL validation checks, analytical cuts, and reconciliation comparisons."""
    # 1. Dynamic SQL Risk Score vs Python Risk Score check
    risk_check = pd.read_sql_query(
        """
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
        FROM sql_risk
        """,
        conn,
    ).iloc[0].to_dict()

    assert risk_check["score_mismatches"] == 0, f"Risk score mismatches: {risk_check}"
    assert risk_check["band_mismatches"] == 0, f"Risk band mismatches: {risk_check}"

    # 2. Portfolio KPIs
    kpis = pd.read_sql_query(
        """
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
        FROM fact_loans
        """,
        conn,
    ).iloc[0].to_dict()

    by_grade = pd.read_sql_query(
        """
        SELECT
            g.grade,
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
        GROUP BY g.grade, g.grade_order
        ORDER BY g.grade_order
        """,
        conn,
    ).to_dict("records")

    by_income_band = pd.read_sql_query(
        """
        SELECT
            b.income_band,
            COUNT(*)                                                           AS total_loans,
            SUM(f.is_resolved)                                                 AS resolved_loans,
            SUM(f.is_default)                                                  AS defaulted_loans,
            ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
            ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
            ROUND(AVG(f.int_rate_pct), 2)                                      AS avg_int_rate_pct,
            ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
            ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
        FROM fact_loans f
        JOIN dim_borrowers b ON f.member_id = b.member_id
        GROUP BY b.income_band_order, b.income_band
        ORDER BY b.income_band_order
        """,
        conn,
    ).to_dict("records")

    by_purpose = pd.read_sql_query(
        """
        SELECT
            p.purpose,
            COUNT(*)                                                           AS total_loans,
            SUM(f.is_resolved)                                                 AS resolved_loans,
            SUM(f.is_default)                                                  AS defaulted_loans,
            ROUND(SUM(f.loan_amnt), 2)                                         AS total_loan_amnt,
            ROUND(AVG(f.loan_amnt), 2)                                         AS avg_loan_amnt,
            ROUND(AVG(f.int_rate_pct), 2)                                      AS avg_int_rate_pct,
            ROUND(SUM(f.is_default) * 100.0 / COUNT(*), 2)                     AS portfolio_default_rate_pct,
            ROUND(SUM(f.is_default) * 100.0 / NULLIF(SUM(f.is_resolved), 0), 2) AS resolved_default_rate_pct
        FROM fact_loans f
        JOIN dim_purpose p ON f.purpose_id = p.purpose_id
        GROUP BY p.purpose
        ORDER BY total_loans DESC
        """,
        conn,
    ).to_dict("records")

    by_risk_band = pd.read_sql_query(
        """
        SELECT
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
        GROUP BY f.risk_band_order, f.risk_band
        ORDER BY f.risk_band_order
        """,
        conn,
    ).to_dict("records")

    by_term = pd.read_sql_query(
        """
        SELECT
            term_months,
            COUNT(*)                                                           AS total_loans,
            SUM(is_default)                                                    AS defaulted_loans,
            ROUND(AVG(int_rate_pct), 2)                                        AS avg_int_rate_pct,
            ROUND(SUM(is_default) * 100.0 / COUNT(*), 2)                       AS portfolio_default_rate_pct
        FROM fact_loans
        GROUP BY term_months
        ORDER BY term_months
        """,
        conn,
    ).to_dict("records")

    by_year = pd.read_sql_query(
        """
        SELECT
            issue_year,
            COUNT(*)                                                           AS total_loans,
            SUM(is_default)                                                    AS defaulted_loans,
            ROUND(SUM(loan_amnt), 2)                                           AS total_loan_amnt,
            ROUND(SUM(is_default) * 100.0 / COUNT(*), 2)                       AS portfolio_default_rate_pct,
            ROUND(SUM(is_default) * 100.0 / NULLIF(SUM(is_resolved), 0), 2)    AS resolved_default_rate_pct
        FROM fact_loans
        GROUP BY issue_year
        ORDER BY issue_year
        """,
        conn,
    ).to_dict("records")

    top_states = pd.read_sql_query(
        """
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
        LIMIT 10
        """,
        conn,
    ).to_dict("records")

    sql_metrics = {
        "validation": risk_check,
        "kpis": kpis,
        "by_grade": by_grade,
        "by_income_band": by_income_band,
        "by_purpose": by_purpose,
        "by_risk_band": by_risk_band,
        "by_term": by_term,
        "by_year": by_year,
        "top_states": top_states,
    }
    SQL_METRICS_PATH.write_text(json.dumps(sql_metrics, indent=2), encoding="utf-8")

    # Reconcile Python vs SQL
    py_metrics = json.loads(PYTHON_METRICS_PATH.read_text(encoding="utf-8"))
    for key, py_val in py_metrics["kpis"].items():
        sql_val = sql_metrics["kpis"][key]
        assert abs(float(py_val) - float(sql_val)) < 1e-6, f"KPI mismatch on {key}: Python={py_val} vs SQL={sql_val}"

    for section in ["by_grade", "by_income_band", "by_purpose", "by_risk_band"]:
        assert py_metrics[section] == sql_metrics[section], f"Mismatch in section {section}"

    return sql_metrics


def main() -> None:
    parser = argparse.ArgumentParser(description="Load warehouse and reconcile SQL vs Python.")
    parser.add_argument("--target", choices=["sqlite", "oracle"], default="sqlite")
    args = parser.parse_args()

    if args.target == "oracle":
        import oracledb  # type: ignore

        conn = oracledb.connect(
            user=os.environ["ORACLE_USER"],
            password=os.environ["ORACLE_PASSWORD"],
            dsn=os.environ["ORACLE_DSN"],
        )
    else:
        conn = load_sqlite_warehouse()

    try:
        sql_metrics = run_sql_validation_and_analytics(conn)
        print("=== SQL VALIDATION & PYTHON-SQL RECONCILIATION PASSED (0 MISMATCHES) ===")
        print("Validation check:", sql_metrics["validation"])
        print("By Term:", pd.DataFrame(sql_metrics["by_term"]).to_string(index=False))
        print("\nBy Year:", pd.DataFrame(sql_metrics["by_year"]).to_string(index=False))
        print("\nTop 10 States by Default Volume:", pd.DataFrame(sql_metrics["top_states"]).to_string(index=False))
    finally:
        conn.close()


if __name__ == "__main__":
    main()
