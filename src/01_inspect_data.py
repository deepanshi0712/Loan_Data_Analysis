"""
01_inspect_data.py
------------------
Phase 1: Dataset Discovery, Schema Inspection, and Raw Data Profiling.

Reads the raw Lending Club CSV file from `data/raw/loan.csv` and prints:
1. Shape (rows, columns) and file size.
2. Exact column names, pandas dtypes, non-null counts, and missing percentages.
3. Duplicate row and ID checks.
4. Distinct values and distributions for key business columns:
   - loan_status, grade, sub_grade, purpose, term, home_ownership, verification_status
5. Summary statistics for numeric columns (loan_amnt, funded_amnt, annual_inc, int_rate, dti, etc.).
"""

from pathlib import Path
import pandas as pd


RAW_DATA_PATH = Path(__file__).resolve().parents[1] / "data" / "raw" / "loan.csv"


def inspect_raw_dataset(csv_path: Path = RAW_DATA_PATH) -> None:
    """Inspect the raw dataset and print a comprehensive schema/profiling summary."""
    if not csv_path.exists():
        raise FileNotFoundError(f"Raw dataset not found at: {csv_path}")

    file_size_mb = csv_path.stat().st_size / (1024 * 1024)
    print(f"=== DATASET FILE: {csv_path.name} ({file_size_mb:.2f} MB) ===")

    # low_memory=False avoids mixed-type chunk warnings during initial audit
    df = pd.read_csv(csv_path, low_memory=False)
    print(f"Rows: {len(df):,} | Columns: {df.shape[1]}")
    print(f"Exact duplicate rows: {df.duplicated().sum():,}")
    if "id" in df.columns:
        print(f"Unique 'id' values: {df['id'].nunique(dropna=False):,}")

    print("\n=== COLUMN SCHEMA & MISSINGNESS ===")
    schema_summary = pd.DataFrame({
        "dtype": df.dtypes.astype(str),
        "non_null": df.notna().sum(),
        "missing_count": df.isna().sum(),
        "missing_pct": (df.isna().mean() * 100).round(2),
        "n_unique": df.nunique(dropna=True),
    })
    pd.set_option("display.max_rows", 200)
    pd.set_option("display.width", 140)
    print(schema_summary)

    # Check key categorical columns if present
    categorical_candidates = [
        "loan_status",
        "grade",
        "purpose",
        "term",
        "home_ownership",
        "verification_status",
        "application_type",
        "pymnt_plan",
        "initial_listing_status",
    ]
    print("\n=== KEY CATEGORICAL DISTRIBUTIONS ===")
    for col in categorical_candidates:
        if col in df.columns:
            print(f"\n-- {col} (missing={df[col].isna().sum():,}) --")
            print(df[col].value_counts(dropna=False))

    # Check key numeric columns
    numeric_candidates = [
        "loan_amnt",
        "funded_amnt",
        "funded_amnt_inv",
        "annual_inc",
        "dti",
        "int_rate",
        "installment",
        "total_pymnt",
        "recoveries",
    ]
    print("\n=== KEY NUMERIC / STRING-NUMERIC SAMPLES ===")
    for col in numeric_candidates:
        if col in df.columns:
            print(f"\n-- {col} (dtype={df[col].dtype}, missing={df[col].isna().sum():,}) --")
            if pd.api.types.is_numeric_dtype(df[col]):
                print(df[col].describe(percentiles=[0.01, 0.25, 0.5, 0.75, 0.95, 0.99]).round(2))
            else:
                print("Sample values:", df[col].dropna().head(5).tolist())


if __name__ == "__main__":
    inspect_raw_dataset()
