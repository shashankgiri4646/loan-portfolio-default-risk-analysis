# Credit Risk & Loan Default Analytics (SQL & Power BI)

An end-to-end credit risk analysis project exploring borrower default rates, loan exposure, and key risk drivers using **MS SQL Server (T-SQL)** and **Power BI**.

---

## Project Overview

This project joins loan application data with borrower profiles to answer practical credit risk questions:
- How do default rates vary across **debt-to-income (DTI) ratio buckets**?
- Which **loan purposes** carry the highest default risk?
- How do **loan amounts** (average, minimum, maximum) differ between defaulted and non-defaulted loans?
- How does **employment status and tenure** relate to borrower default probability?

---

## Tech Stack

- **Database / Querying:** MS SQL Server (T-SQL) — CTEs, `CASE` bucketing, `JOIN`s, safe type casting, and custom ordering
- **BI & Visualization:** Power BI Desktop & Power Query (automated folder-based CSV ingestion)
- **Data Format:** CSV files (`loan_applications`, `borrower_profiles`)

---

## Data Model

| Table | Key Column | Description |
| :--- | :--- | :--- |
| `loan_applications` | `borrower_id` | Loan-level metrics including `loan_amount`, `loan_purpose`, `dti_ratio`, and `defaulted` status |
| `borrower_profiles` | `borrower_id` | Borrower attributes including `employment_status` and `years_employed` |[cite: 1, 2, 3, 4, 5, 6, 7]

---

## Key Analyses Included

1. **DTI Ratio Bucket Analysis**
   - Segments borrowers into `0-19`, `20-29`, `30-39`, `40-49`, and `50+` DTI bands to measure total loans, total defaults, and default percentage.[cite: 1]
2. **Default Rate by Loan Purpose**
   - Ranks loan categories from highest to lowest default rate to highlight high-risk lending segments.[cite: 2]
3. **Loan Exposure Summary (Default vs. Non-Default)**
   - Compares total loan volume, average loan amount, minimum loan, and maximum loan across `defaulted` status.[cite: 3]
4. **Employment Status Risk**
   - Joins `loan_applications` and `borrower_profiles` to evaluate default rates by employment status.[cite: 4]
5. **Employment Tenure Cohorts**
   - Groups borrowers into multi-tier (`<2 years`, `2-5 years`, `6-10 years`, `10+ years`) and binary (`<2 years` vs. `2+ years`) tenure brackets with custom chronological sorting.[cite: 5, 6, 7]

---

## SQL Server (T-SQL) Highlights

Queries in this repository are adapted for **MS SQL Server** to handle common dialect differences:
- **CTEs (`WITH`)** instead of referencing `SELECT` column aliases inside `GROUP BY` or `ORDER BY`
- **Safe percentage math** using `CAST(... AS FLOAT)` / `DECIMAL(5, 2)` and `NULLIF(COUNT(*), 0)` to prevent integer division truncation and divide-by-zero errors
- **`BIT`-safe aggregation** using `SUM(CAST(defaulted AS INT))`
- **Custom bucket sorting** via explicit numeric sort keys (`tenure_order`, `group_order`)

---

## Power BI Data Ingestion Workflow

To load multiple CSV exports in one go:
1. Place all matching CSV files in a single dedicated folder.
2. In Power BI Desktop, go to **Home > Get data > More... > Folder**.
3. Select **Combine > Combine and Transform Data** to open Power Query.
4. Verify headers, data types, and filter `Extension = .csv` before clicking **Close & Apply**.

---

## Repository Structure

```text
├── data/                # Source CSV files (or link to dataset)
├── sql/                 # T-SQL analysis scripts
├── powerbi/             # .pbix dashboard file
├── images/              # Dashboard screenshots
└── README.md
