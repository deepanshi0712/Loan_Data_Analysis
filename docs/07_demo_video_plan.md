# 7. Project Demonstration Video Plan (5–7 Minutes)

## Target Audience
Hiring managers, Senior Data Analysts, BI Managers, and Credit Risk Analytics teams.

---

## Video Structure & Script Outline

### Segment 1: Business Context & Architecture (0:00 – 0:50)
- **Visual:** `README.md` architecture diagram & `docs/01_problem_statement_and_kpis.md`.
- **Talking Points:**
  - Business problem: identifying borrower default drivers on `39,717` Lending Club loans (`$445.60M` principal) and building an auditable risk dashboard.
  - Explain the 3-layer stack: Python (cleaning/DQ) → Oracle SQL (star schema/risk views) → Power BI (interactive reporting) with strict 3-way reconciliation.

### Segment 2: Python Data Inspection & Cleaning (0:50 – 2:15)
- **Visual:** `src/01_inspect_data.py`, `src/02_clean_and_validate.py`, and `docs/04_data_quality_report.md`.
- **Talking Points:**
  - Show raw audit findings: `111` columns reduced to `62` analytical columns (`54` all-null + `9` constant columns removed).
  - Highlight real-world fixes caught by profiling: trimming `' 36 months'` whitespace, stripping `%` from `int_rate`/`revol_util`, fixing **90 pre-1969 century-pivot dates** in `earliest_cr_line`, and investigating extreme loan amounts (`>$29,250` IQR fence → `20.57%` default rate vs `13.96%`).
  - Explain why outliers were **flagged** rather than deleted to protect portfolio reconciliation.

### Segment 3: Oracle Star Schema & Analytical SQL (2:15 – 3:45)
- **Visual:** `docs/03_er_diagram.md`, `sql/01_ddl_schema.sql`, `sql/04_analytical_queries.sql`, `sql/05_powerbi_views.sql`.
- **Talking Points:**
  - Walk through the star schema (`FACT_LOANS` linked to `DIM_BORROWERS`, `DIM_GRADE`, `DIM_PURPOSE`).
  - Highlight dynamic SQL recomputation of `risk_score` and `risk_band` (`0` mismatches across `39,717` rows).
  - Show default rate stratification across Grade (`5.97%` to `31.96%`), Income Band (`18.43%` to `10.54%`), Purpose (`small_business` at `25.98%`), and Composite Risk Band (`6.52%` to `29.70%`).

### Segment 4: Interactive Dashboard & Drill-Downs (3:45 – 5:15)
- **Visual:** `powerbi/interactive_risk_dashboard.html` (and/or Power BI Desktop built via `powerbi/POWER_BI_BUILD_GUIDE.md`).
- **Talking Points:**
  - Show executive KPI banner (`39,717` loans, `$445.60M`, `5,627` defaults, `14.17%` portfolio rate, `$11,219` avg loan).
  - Demonstrate interactive slicers (e.g., filtering `60 months` vs `36 months`, toggling `Resolved Only` `14.59%` vs `All Issued Loans` `14.17%`).
  - Click Grade `D` or `E` to demonstrate **Sub-Grade drill-down** and explain the 4 configured Power BI drill-down hierarchies.

### Segment 5: Cross-Tool Reconciliation & Business Takeaways (5:15 – 6:15)
- **Visual:** `docs/05_reconciliation_report.md` and `docs/06_business_insights.md`.
- **Talking Points:**
  - Show the Python vs SQL vs DAX tie-out table (`0` variance across counts, dollars, and default rates).
  - Close with 3 concrete banking recommendations (tightening `small_business` & `60-month` underwriting, capping jumbo `>$29.25K` exposure in Critical Risk, and focusing loss mitigation on `Debt Consolidation` volume).
