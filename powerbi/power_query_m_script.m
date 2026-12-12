// =============================================================================
// Power Query M Script for Power BI Desktop
// Option A: Connect directly to Oracle Reporting View VW_PBI_LOAN_RISK_DETAIL
// Option B: Connect directly to cleaned CSV (data/processed/loans_clean.csv)
// =============================================================================

// --- OPTION A: Oracle Database Source ---
// Replace ServerDSN and SchemaOwner with your Oracle connection details.
/*
let
    Source = Oracle.Database("localhost:1521/XEPDB1", [HierarchicalNavigation=true]),
    Schema = Source{[Schema="LOAN_RISK"]}[Data],
    ViewData = Schema{[Name="VW_PBI_LOAN_RISK_DETAIL"]}[Data]
in
    ViewData
*/

// --- OPTION B: Cleaned CSV Source (Reproducible Local Mode) ---
let
    Source = Csv.Document(
        File.Contents("C:\Users\DEEPANSHI\OneDrive\Desktop\Loan_Data_Analysis\data\processed\loans_clean.csv"),
        [Delimiter=",", Columns=62, Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    TypedTable = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"loan_id", Int64.Type},
            {"member_id", Int64.Type},
            {"issue_date", type date},
            {"issue_year", Int64.Type},
            {"issue_month", Int64.Type},
            {"loan_amnt", type number},
            {"funded_amnt", type number},
            {"funded_amnt_inv", type number},
            {"term_months", Int64.Type},
            {"int_rate_pct", type number},
            {"installment", type number},
            {"grade", type text},
            {"sub_grade", type text},
            {"purpose", type text},
            {"purpose_label", type text},
            {"annual_inc", type number},
            {"annual_inc_capped", type number},
            {"emp_length_years", type number},
            {"dti", type number},
            {"delinq_2yrs", Int64.Type},
            {"earliest_cr_line_date", type date},
            {"credit_history_years", type number},
            {"inq_last_6mths", Int64.Type},
            {"open_acc", Int64.Type},
            {"pub_rec", Int64.Type},
            {"pub_rec_bankruptcies", Int64.Type},
            {"revol_bal", type number},
            {"revol_util_pct", type number},
            {"total_acc", Int64.Type},
            {"loan_status", type text},
            {"is_default", Int64.Type},
            {"is_resolved", Int64.Type},
            {"out_prncp", type number},
            {"total_pymnt", type number},
            {"total_rec_prncp", type number},
            {"total_rec_int", type number},
            {"total_rec_late_fee", type number},
            {"recoveries", type number},
            {"collection_recovery_fee", type number},
            {"last_pymnt_date", type date},
            {"last_pymnt_amnt", type number},
            {"last_credit_pull_date", type date},
            {"loan_to_income_ratio", type number},
            {"installment_to_monthly_inc", type number},
            {"income_band_order", Int64.Type},
            {"income_band", type text},
            {"loan_amount_band_order", Int64.Type},
            {"loan_amount_band", type text},
            {"is_extreme_loan_amnt", Int64.Type},
            {"is_income_outlier", Int64.Type},
            {"risk_score", Int64.Type},
            {"risk_band_order", Int64.Type},
            {"risk_band", type text}
        }
    ),
    AddedDisplayColumns = Table.AddColumn(
        TypedTable,
        "default_category",
        each if [is_default] = 1 then "Defaulted" else "Non-Default",
        type text
    ),
    AddedLifecycleColumn = Table.AddColumn(
        AddedDisplayColumns,
        "lifecycle_stage",
        each if [is_resolved] = 1 then "Resolved" else "Active (Current)",
        type text
    )
in
    AddedLifecycleColumn
