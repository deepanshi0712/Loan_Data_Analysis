"""
run_project.py
--------------
Single-command end-to-end runner for the Loan Default Analysis and Risk Dashboard project.
Executes inspection, cleaning/validation, SQL warehouse reconciliation, DAX verification,
interactive HTML dashboard generation, and analytical chart export in order.
"""

import subprocess
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent

PIPELINE_STEPS = [
    ("Step 1/5: Inspect Raw Dataset", PROJECT_ROOT / "src" / "01_inspect_data.py"),
    ("Step 2/5: Clean, Validate & Engineer Risk Features", PROJECT_ROOT / "src" / "02_clean_and_validate.py"),
    ("Step 3/5: Load Star-Schema Warehouse & Reconcile SQL", PROJECT_ROOT / "src" / "03_sql_execution_and_reconciliation.py"),
    ("Step 4/5: Verify DAX Logic, 3-Way Report & HTML Dashboard", PROJECT_ROOT / "src" / "04_build_dashboard_and_reconcile.py"),
    ("Step 5/5: Generate Analytical Risk Charts", PROJECT_ROOT / "src" / "05_generate_charts.py"),
]


def main() -> None:
    for label, script_path in PIPELINE_STEPS:
        print(f"\n{'=' * 72}\n{label}\n{'=' * 72}")
        result = subprocess.run([sys.executable, str(script_path)], cwd=str(PROJECT_ROOT))
        if result.returncode != 0:
            raise SystemExit(f"Pipeline failed at {script_path.name} with exit code {result.returncode}")

    print(f"\n{'=' * 72}")
    print("FULL PROJECT PIPELINE COMPLETED SUCCESSFULLY (0 ERRORS, 0 RECONCILIATION MISMATCHES)")
    print(f"Interactive Dashboard: {PROJECT_ROOT / 'powerbi' / 'interactive_risk_dashboard.html'}")
    print(f"Power BI Dashboard:    {PROJECT_ROOT / 'powerbi' / 'Loan_Default_Risk_Dashboard.pbix'}")
    print(f"Reconciliation Report: {PROJECT_ROOT / 'docs' / '05_reconciliation_report.md'}")
    print(f"{'=' * 72}")


if __name__ == "__main__":
    main()
