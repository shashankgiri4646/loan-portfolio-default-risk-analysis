use  [loan risk analysis]

--overall defaults

select COUNT(*) as Total_loans,
sum(cast(defaulted as int)) as Total_defaults,
round(sum(cast(defaulted as float))/count(*)*100,2) as default_percent
from loan_applications;

---default rate by credit score bucket---

WITH credit_buckets AS (
    SELECT
        CASE
            WHEN bp.credit_score BETWEEN 520 AND 599 THEN '520-599'
            WHEN bp.credit_score BETWEEN 600 AND 649 THEN '600-649'
            WHEN bp.credit_score BETWEEN 650 AND 699 THEN '650-699'
            WHEN bp.credit_score BETWEEN 700 AND 749 THEN '700-749'
            WHEN bp.credit_score >= 750 THEN '750+'
            ELSE 'Below 520'
        END AS credit_score_bucket,
        la.defaulted
    FROM loan_applications la
    JOIN borrower_profiles bp
        ON la.borrower_id = bp.borrower_id
)

SELECT
    credit_score_bucket,
    COUNT(*) AS total_loans,
    SUM(CAST(defaulted AS INT)) AS total_defaults,
    ROUND(
        SUM(CAST(defaulted AS FLOAT)) / COUNT(*) * 100,
        2
    ) AS default_percent
FROM credit_buckets
GROUP BY credit_score_bucket
ORDER BY credit_score_bucket;


---default rate by dti---

WITH bucketed_loans AS (
    SELECT
        CASE
            WHEN dti_ratio < 20 THEN '0-19'
            WHEN dti_ratio BETWEEN 20 AND 29 THEN '20-29'
            WHEN dti_ratio BETWEEN 30 AND 39 THEN '30-39'
            WHEN dti_ratio BETWEEN 40 AND 49 THEN '40-49'
            ELSE '50+'
        END AS dti_ratio_bucket,
        defaulted
    FROM loan_applications
)
SELECT
    dti_ratio_bucket,
    COUNT(*) AS total_loans,
    SUM(CAST(defaulted AS INT)) AS total_defaults,
    CAST(SUM(CAST(defaulted AS FLOAT)) * 100.0 / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_percent
FROM bucketed_loans
GROUP BY dti_ratio_bucket
ORDER BY dti_ratio_bucket;


---default rate by loan purposes---
SELECT
    loan_purpose,
    COUNT(*) AS total_loans,
    SUM(CAST(defaulted AS INT)) AS total_defaults,
    CAST(SUM(CAST(defaulted AS FLOAT)) * 100.0 / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_percent
FROM loan_applications
GROUP BY loan_purpose
ORDER BY default_percent DESC;

---default rate by loan amount---
SELECT
    defaulted,
    COUNT(*) AS total_loans,
    CAST(ROUND(AVG(CAST(loan_amount AS FLOAT)), 0) AS BIGINT) AS avg_loan_amount,
    MIN(loan_amount) AS min_loan,
    MAX(loan_amount) AS max_loan
FROM loan_applications
GROUP BY defaulted;

---default rate by employment status---
SELECT
    bp.employment_status,
    COUNT(*) AS total_loans,
    SUM(CAST(la.defaulted AS INT)) AS total_defaults,
    CAST(SUM(CAST(la.defaulted AS FLOAT)) * 100.0 / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_percent
FROM loan_applications AS la
JOIN borrower_profiles AS bp
    ON la.borrower_id = bp.borrower_id
GROUP BY bp.employment_status
ORDER BY default_percent DESC;

---default rate by employment tenure---

WITH tenure_loans AS (
    SELECT
        CASE
            WHEN bp.years_employed < 2 THEN '<2 years'
            WHEN bp.years_employed < 6 THEN '2-5 years'
            WHEN bp.years_employed < 11 THEN '6-10 years'
            ELSE '10+ years'
        END AS employment_tenure,
        CASE
            WHEN bp.years_employed < 2 THEN 1
            WHEN bp.years_employed < 6 THEN 2
            WHEN bp.years_employed < 11 THEN 3
            ELSE 4
        END AS tenure_order,
        la.defaulted
    FROM loan_applications AS la
    JOIN borrower_profiles AS bp
        ON la.borrower_id = bp.borrower_id
)
SELECT
    employment_tenure,
    COUNT(*) AS total_loans,
    SUM(CAST(defaulted AS INT)) AS total_defaults,
    CAST(SUM(CAST(defaulted AS FLOAT)) * 100.0 / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_percent
FROM tenure_loans
GROUP BY employment_tenure, tenure_order
ORDER BY tenure_order ASC;

---default rate by employment group---

WITH grouped_loans AS (
    SELECT
        CASE
            WHEN bp.years_employed < 2 THEN '<2 years'
            ELSE '2+ years'
        END AS employment_group,
        CASE
            WHEN bp.years_employed < 2 THEN 1
            ELSE 2
        END AS group_order,
        la.defaulted
    FROM loan_applications AS la
    JOIN borrower_profiles AS bp
        ON la.borrower_id = bp.borrower_id
)
SELECT
    employment_group,
    COUNT(*) AS total_loans,
    SUM(CAST(defaulted AS INT)) AS total_defaults,
    CAST(SUM(CAST(defaulted AS FLOAT)) * 100.0 / NULLIF(COUNT(*), 0) AS DECIMAL(5, 2)) AS default_percent
FROM grouped_loans
GROUP BY employment_group, group_order
ORDER BY group_order;