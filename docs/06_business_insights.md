# 6. Business Insights & Lending Risk Recommendations

All findings below are derived directly from the reconciled Lending Club portfolio (`39,717` issued loans totaling `$445,602,650.00` in loan principal, `5,627` `Charged Off` defaults, `$68,111,375.00` in defaulted principal, `14.17%` portfolio default rate / `14.59%` resolved-loan default rate).

---

## Key Empirical Findings

### 1. Credit Grade Strongly Stratifies Default Risk (5.35x Spread from Grade A to G)
- **Grade A** (`10,085` loans, `$86.98M`): **`5.97%`** default rate at `7.34%` average interest rate.
- **Grade B** (`12,020` loans, `$133.65M` — largest volume segment): **`11.86%`** default rate (`1,425` defaults — largest absolute default count).
- **Grade C–D** (`13,405` combined loans): **`16.63%`** (Grade C) to **`21.07%`** (Grade D).
- **Grade E–G** (`4,207` combined loans, `$70.69M`): Escalates sharply from **`25.16%`** (Grade E) and **`30.41%`** (Grade F) to **`31.96%`** (Grade G).
- **Takeaway:** While Grades E–G carry the highest default *rates*, **Grades B, C, and D generate `69.1%` (`3,890` / `5,627`) of total defaulted loans** due to portfolio volume.

### 2. Lower-Income Borrowers Default at ~1.7x the Rate of Upper-Middle Income Borrowers
- **Low Income (`<$30K`):** `3,799` loans | **`18.43%`** default rate (avg loan `$5,392.92`).
- **Lower-Middle (`$30K–$60K`):** `16,181` loans | **`15.60%`** default rate (`2,524` defaults — highest default count across income tiers).
- **Middle (`$60K–$90K`):** `11,409` loans | **`13.31%`** default rate.
- **Upper-Middle (`$90K–$120K`):** `4,553` loans | **`10.54%`** default rate.
- **High Income (`$120K+`):** `3,775` loans | **`10.70%`** default rate (avg loan `$17,222.79`).

### 3. Small Business Loans Exhibit Nearly Double the Portfolio Default Rate
- **Small Business (`1,828` loans, `$24.80M`):** **`25.98%`** default rate (`27.08%` on resolved loans) — the highest-risk purpose by a wide margin.
- **Debt Consolidation (`18,641` loans, `$236.65M` — `46.9%` of all loans):** **`14.84%`** default rate (`2,767` defaults — nearly half of all portfolio defaults).
- **Lower-Risk Purposes:** `wedding` (`10.14%`), `major_purchase` (`10.15%`), `car` (`10.33%`), and `credit_card` (`10.57%`) perform significantly better than portfolio average (`14.17%`).

### 4. 60-Month Loan Terms Double Default Probability Compared to 36-Month Terms
- **36-Month Term (`29,096` loans):** **`11.09%`** default rate (`11.00%` avg interest rate).
- **60-Month Term (`10,621` loans):** **`22.60%`** default rate (`14.81%` avg interest rate) — more than **2x** the 36-month default rate.

### 5. Extreme / Jumbo Loan Amounts (`>$29,250`) Carry Elevated Risk
- Standard Loans (`<= $29,250`, `38,487` loans): **`13.96%`** default rate (avg `$10,521.75`).
- Extreme / IQR-Outlier Loans (`> $29,250`, `1,230` loans): **`20.57%`** default rate (avg `$33,050.45`).

### 6. Composite Risk Scorecard Separates Risk Cleanly (6.52% to 29.70%)
- **1 - Low Risk (`13,062` loans):** **`6.52%`** default rate
- **2 - Moderate Risk (`15,423` loans):** **`13.56%`** default rate
- **3 - High Risk (`7,788` loans):** **`21.33%`** default rate
- **4 - Critical Risk (`3,444` loans):** **`29.70%`** default rate (`32.44%` on resolved loans)

### 7. Low Post-Charge-Off Recovery & Selection Effects
- **Recoveries:** Only **`$3,781,917.24`** was recovered across **`$68,111,375.00`** of defaulted principal (**`5.55%`** gross recovery rate), meaning prevention at underwriting drives nearly all credit P&L impact.
- **Home Ownership & Verification:** `RENT` borrowers default at **`15.02%`** vs **`13.18%`** for `MORTGAGE`. `Verified` applications default at **`16.01%`** vs **`12.66%`** for `Not Verified`, reflecting risk-triggered verification rather than lower creditworthiness of verification itself.

---

## Actionable Underwriting & Portfolio Recommendations

1. **Tighten Underwriting on High-Risk Intersections:** Apply stricter DTI (`<20%`) and Loan-to-Income (`<0.25`) caps for `small_business` loans and `60-month` terms in Grades `D`–`G`.
2. **Require Collateral / Co-Signer or Lower Max Ticket for Jumbo Loans (`>$29.25K`):** Jumbo unsecured personal loans default at `20.57%` with `$33K` average ticket sizes; require verified income + `<=36-month` term or lower exposure caps in `Critical Risk` (`score >= 61`).
3. **Price 60-Month Risk Adequately & Incentivize 36-Month Refinancing:** Shift borderline Grade `C`–`E` applicants from 60-month to smaller 36-month structures where default risk drops from `22.60%` to `11.09%`.
4. **Prioritize Loss-Mitigation Monitoring on Top Exposure Segments:** Focus early-warning collections on `Debt Consolidation` (`2,767` defaults) and high-volume states (`CA`: `1,125` defaults / `15.85%`; `FL`: `504` defaults / `17.59%`).
