-- ============================================================
-- BANK LOAN ANALYTICS — analysis queries (PostgreSQL)
-- Dataset: financial_loan.csv (38,576 loans)
-- ============================================================

\echo '--- 1. HEADLINE KPIs ---'
SELECT
    COUNT(id)                              AS total_applications,
    SUM(loan_amount)                       AS total_funded,
    SUM(total_payment)                     AS total_received,
    ROUND(AVG(int_rate) * 100, 2)          AS avg_interest_rate_pct,
    ROUND(AVG(dti) * 100, 2)               AS avg_dti_pct
FROM loans;

\echo '--- 2. GOOD vs BAD LOAN SPLIT (window function for % of total) ---'
SELECT
    CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        ELSE 'Bad Loan'
    END AS loan_quality,
    COUNT(id)                                            AS loan_count,
    ROUND(100.0 * COUNT(id) / SUM(COUNT(id)) OVER (), 2) AS pct_of_total,
    SUM(loan_amount)                                     AS funded,
    SUM(total_payment)                                   AS received
FROM loans
GROUP BY loan_quality;

\echo '--- 3. MONTH-OVER-MONTH TREND ---'
SELECT
    DATE_TRUNC('month', issue_date) AS month,
    COUNT(id)          AS applications,
    SUM(loan_amount)   AS funded,
    SUM(total_payment) AS received
FROM loans
GROUP BY DATE_TRUNC('month', issue_date)
ORDER BY month;

\echo '--- 4. BY STATE ---'
SELECT address_state, COUNT(id) AS applications, SUM(loan_amount) AS funded
FROM loans GROUP BY address_state ORDER BY funded DESC LIMIT 10;

\echo '--- 5. BY PURPOSE ---'
SELECT purpose, COUNT(id) AS applications, SUM(loan_amount) AS funded
FROM loans GROUP BY purpose ORDER BY funded DESC;

\echo '--- 6. BY TERM ---'
SELECT term, COUNT(id) AS applications, SUM(loan_amount) AS funded
FROM loans GROUP BY term ORDER BY term;

\echo '--- 7. BY GRADE, with running total (window function) ---'
SELECT
    grade,
    COUNT(id)          AS applications,
    SUM(loan_amount)   AS funded,
    SUM(SUM(loan_amount)) OVER (ORDER BY grade) AS running_funded
FROM loans
GROUP BY grade
ORDER BY grade;

\echo '--- 8. BAD-LOAN RATE BY GRADE (CTE — the risk insight) ---'
WITH by_grade AS (
    SELECT
        grade,
        COUNT(*) AS total,
        COUNT(*) FILTER (WHERE loan_status = 'Charged Off') AS charged_off
    FROM loans
    GROUP BY grade
)
SELECT
    grade,
    total,
    charged_off,
    ROUND(100.0 * charged_off / total, 2) AS bad_loan_rate_pct
FROM by_grade
ORDER BY grade;
