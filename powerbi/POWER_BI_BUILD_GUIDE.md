# Power BI Dashboard Build & Assembly Guide (`Loan_Default_Risk_Dashboard.pbix`)

> **Build Note:** Power BI Desktop creates binary `.pbix` archives interactively via its GUI (`PBIDesktop.exe`). Every theme color, DAX measure, Power Query M script, sort order, slicer, and drill-down hierarchy is pre-authored in `powerbi/` so you can assemble and save `Loan_Default_Risk_Dashboard.pbix` directly inside Power BI Desktop.

---

## Step 1: Load Data & Apply Theme

1. Open **Power BI Desktop**.
2. Go to **Home → Get Data → Blank Query → Advanced Editor** and paste `powerbi/power_query_m_script.m` (rename the query to `Loans`).
   - Use **Option A** to connect directly to Oracle view `VW_PBI_LOAN_RISK_DETAIL`, or **Option B** to load `data/processed/loans_clean.csv`.
3. Alternatively, import the 4 normalized tables (`dim_grade`, `dim_purpose`, `dim_borrowers`, `fact_loans`) from Oracle or `data/processed/oracle_tables/*.csv` and verify `1:N` single-direction relationships on `member_id`, `grade`, and `purpose_id`.
4. Go to **View → Themes → Browse for themes** and select `powerbi/banking_risk_theme.json`.

---

## Step 2: Configure Sort-By Columns & Data Formatting

In **Model / Table View**, configure custom sort columns so bands never sort alphabetically:
- `income_band` → Sort by `income_band_order` (`1` to `5`)
- `loan_amount_band` → Sort by `loan_amount_band_order` (`1` to `5`)
- `risk_band` → Sort by `risk_band_order` (`1` to `4`)
- `purpose_label` → Format cleanly; `int_rate_pct` as Decimal (`0.00`), `loan_amnt` as Currency (`$#,##0`).

---

## Step 3: Create DAX Measures

Create a dedicated `_Measures` display folder/table and add all measures from `powerbi/dax_measures.dax`, formatting percentages (`Overall Default Rate`, `Closed-Loan Default Rate`, `Loan Default Rate by Grade`) as `0.00%` and dollar KPIs as `$#,##0`.

---

## Step 4: Dashboard Pages, Visuals, Slicers & Drill-Downs

### Page 1 — Executive Credit Risk Overview

- **Top KPI Banner (6 Cards):**
  1. `Total Loan Applications` (`39,717`)
  2. `Total Loan Amount` (`$445.60M`)
  3. `Total Defaulted Loans` (`5,627`)
  4. `Overall Default Rate` (`14.17%`)
  5. `Average Loan Amount` (`$11,219`)
  6. `Closed-Loan Default Rate` (`14.59%`, tooltip/secondary card)

- **Core Visuals (6 Charts):**
  1. **Default Rate & Loan Volume by Grade (Line & Clustered Column Chart):**
     - X-Axis: `grade` (drillable to `sub_grade`) | Column Y-Axis: `Total Loan Applications` | Line Y-Axis: `Overall Default Rate` (with `Loan Default Rate by Grade` tooltip).
  2. **Default Rate by Income Band (Clustered Bar/Column Chart):**
     - Axis: `income_band` | Values: `Overall Default Rate`, `Total Loan Applications`.
  3. **Default Rate by Loan Purpose (Horizontal Bar Chart):**
     - Y-Axis: `purpose_label` | X-Axis: `Overall Default Rate` | Conditional color from `[Risk Rate Color]`.
  4. **Risk Category Distribution (Stacked Column + Line Chart):**
     - X-Axis: `risk_band` | Columns: `Total Non-Default Loans` & `Total Defaulted Loans` | Line: `Overall Default Rate`.
  5. **Loan Amount Distribution (Clustered Column Chart):**
     - X-Axis: `loan_amount_band` | Y-Axis: `Total Loan Applications` & `Overall Default Rate` (highlights extreme loans `>$29.25K` at `20.57%`).
  6. **Default vs Non-Default Comparison (Donut Chart + Decomposition Matrix):**
     - Legend: `default_category` (`Non-Default` `85.83%` vs `Defaulted` `14.17%`) | Values: `Total Loan Applications` & `Total Loan Amount`.

### Page 2 — Underwriting Deep Dive & Geographic Exposure

- **Grade × Term Matrix:** `grade` rows × `term_months` (`36` vs `60`) columns showing `Overall Default Rate` and `Total Loan Amount`.
- **Origination Cohort Trend (2007–2011):** `issue_year` line/area chart tracking volume growth vs default rate.
- **US State Risk Filled Map:** `addr_state` shaded by `Overall Default Rate`, bubble size = `Total Defaulted Loans`.

### Interactive Slicers (Synced Across Pages)

- `grade` (Button/Tile Slicer: A–G)
- `income_band` (Dropdown)
- `purpose_label` (Dropdown with Search)
- `term_months` (36 vs 60 Months)
- `risk_band` (Low / Moderate / High / Critical)
- `lifecycle_stage` (`Resolved` vs `Active (Current)` — lets executives toggle between Portfolio Basis `14.17%` and Closed-Loan Basis `14.59%`)

### 4 Configured Drill-Down Hierarchies

1. **Credit Risk Hierarchy:** `grade` → `sub_grade` → `loan_id` (Inspects which exact sub-grades inside D/E/F drive spikes).
2. **Purpose & Term Hierarchy:** `purpose_label` → `term_months` → `grade` (Reveals e.g. 60-month `small_business` loans).
3. **Borrower Financial Hierarchy:** `income_band` → `loan_amount_band` → `home_ownership` (Shows how jumbo loans behave inside lower/middle income tiers).
4. **Geographic & Cohort Hierarchy:** `addr_state` → `issue_year` → `risk_band` (Drills from state default exposure like `CA`/`FL` into origination vintages).
