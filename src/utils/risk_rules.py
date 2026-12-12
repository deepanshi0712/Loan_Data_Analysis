"""
risk_rules.py
-------------
Shared business rules, mappings, and classification helpers used across
Python data cleaning, SQL validation, and cross-tool reconciliation.
"""

GRADE_RISK_POINTS = {
    "A": 5,
    "B": 15,
    "C": 25,
    "D": 35,
    "E": 45,
    "F": 55,
    "G": 65,
}

GRADE_DESCRIPTIONS = {
    "A": "Prime / Very Low Risk",
    "B": "Near-Prime / Low-Moderate Risk",
    "C": "Standard / Moderate Risk",
    "D": "Sub-Standard / Elevated Risk",
    "E": "Non-Prime / High Risk",
    "F": "Deep Non-Prime / Very High Risk",
    "G": "Speculative / Severe Risk",
}

PURPOSE_LABELS = {
    "debt_consolidation": "Debt Consolidation",
    "credit_card": "Credit Card Refinancing",
    "other": "Other",
    "home_improvement": "Home Improvement",
    "major_purchase": "Major Purchase",
    "small_business": "Small Business",
    "car": "Auto / Car",
    "wedding": "Wedding",
    "medical": "Medical",
    "moving": "Moving / Relocation",
    "vacation": "Vacation",
    "house": "House / Home Purchase",
    "educational": "Educational",
    "renewable_energy": "Renewable Energy",
}

EMP_LENGTH_MAP = {
    "< 1 year": 0.5,
    "1 year": 1.0,
    "2 years": 2.0,
    "3 years": 3.0,
    "4 years": 4.0,
    "5 years": 5.0,
    "6 years": 6.0,
    "7 years": 7.0,
    "8 years": 8.0,
    "9 years": 9.0,
    "10+ years": 10.0,
}

STATUS_CANONICAL_MAP = {
    "FULLY PAID": "Fully Paid",
    "CHARGED OFF": "Charged Off",
    "CURRENT": "Current",
}

DEFAULT_STATUSES = {"Charged Off"}
RESOLVED_STATUSES = {"Fully Paid", "Charged Off"}


def classify_income_band(annual_inc: float) -> tuple[int, str]:
    """Assign deterministic income band order and label from annual income."""
    if annual_inc < 30000:
        return 1, "Low (<$30K)"
    if annual_inc < 60000:
        return 2, "Lower-Middle ($30K-$60K)"
    if annual_inc < 90000:
        return 3, "Middle ($60K-$90K)"
    if annual_inc < 120000:
        return 4, "Upper-Middle ($90K-$120K)"
    return 5, "High ($120K+)"


def classify_loan_amount_band(loan_amnt: float) -> tuple[int, str]:
    """Assign deterministic loan size band aligned with IQR outlier threshold ($29,250)."""
    if loan_amnt <= 5000:
        return 1, "Small (<=$5K)"
    if loan_amnt <= 10000:
        return 2, "Standard ($5K-$10K)"
    if loan_amnt <= 20000:
        return 3, "Medium ($10K-$20K)"
    if loan_amnt <= 29250:
        return 4, "Large ($20K-$29.25K)"
    return 5, "Extreme (>$29.25K)"


def classify_risk_band(risk_score: int) -> tuple[int, str]:
    """Map composite underwriting risk score to standardized 4-tier risk band."""
    if risk_score <= 20:
        return 1, "1 - Low Risk"
    if risk_score <= 40:
        return 2, "2 - Moderate Risk"
    if risk_score <= 60:
        return 3, "3 - High Risk"
    return 4, "4 - Critical Risk"
