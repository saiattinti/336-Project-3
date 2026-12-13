"""Offline UI fixtures calculated from the bundled NJ HMDA CSV."""
EXAMPLES = {
    "How many applications are there by loan type?": (
        """SELECT loan_type_name, COUNT(*) AS applications
FROM p2_application JOIN p2_loan_type USING (loan_type)
GROUP BY loan_type_name ORDER BY applications DESC;""",
        """loan_type_name | applications
Conventional | 250133
FHA-insured | 81517
VA-guaranteed | 15845
FSA/RHS-guaranteed | 2068""",
        "Conventional loans account for 250,133 of the 349,563 applications.",
    ),
    "How many loan amounts exceed applicant income?": (
        """SELECT COUNT(*) AS applications FROM p2_application
WHERE loan_amount_000s > applicant_income_000s;""",
        "applications\n260878",
        "In 260,878 applications, the loan amount exceeded the reported income.",
    ),
    "What is the most common denial reason?": (
        """SELECT denial_reason_name, COUNT(*) AS mentions
FROM p2_application_denial JOIN p2_denial_reason USING (denial_reason)
GROUP BY denial_reason_name ORDER BY mentions DESC LIMIT 1;""",
        "denial_reason_name | mentions\nDebt-to-income ratio | 11821",
        "Debt-to-income ratio was the most frequently listed reason, with 11,821 mentions.",
    ),
}
