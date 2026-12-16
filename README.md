# Lending Club Loan Default & Profitability Analysis

SQL and Power BI analysis of **38,577 completed consumer loans** (2007–2011) to see which borrower segments drive defaults, whether interest rates actually cover those losses, and which lending rules improve net profit.

Dataset Link : https://www.kaggle.com/datasets/puneetpainuly/bank-loan-dataset 

## Summary Metrics

- **Completed Loans Analyzed:** 38,577 (removed active/in-progress loans)
- **Total Funded Amount:** $416.0M
- **Overall Default Rate (Charged Off):** 14.6%
- **Principal Lost:** $43.8M (10.5% of total lent)
- **Net Profit (Life of Loans):** $41.8M (10.0% return)

**Core Takeaway:** High default rates alone don't mean a loan loses money. Lower credit grades (E–G) default frequently, yet their higher interest rates still keep them profitable. The only segment that actually loses money is **60-month small-business loans**.

---

## Dashboard Preview

### Page 1: Portfolio Overview
![Page 1 Overview](images/Loan1.png)

### Page 2: Default Risk Drivers
![Page 2 Risk Drivers](images/Loan2.png)

### Page 3: Profitability & Policy Simulation
![Page 3 Profit and Policy](images/Loan3.png)

---

## How I Built This

1. **Data Prep (MySQL 8):** Trimmed the raw LendingClub file (39,717 rows, 111 columns) down to 17 core lending columns and imported it into `loan_raw`.
2. **Cleaning View (`loan_clean`):** Standardized percentage strings (`int_rate`), parsed issue years, bucketed income, DTI, and employment length using `CASE WHEN`, filtered to completed loans (`Fully Paid` vs. `Charged Off`), and calculated `principal_lost` and `net_profit`.
3. **SQL Analysis:** Used CTEs, `GROUP BY`/`HAVING`, and Window Functions (`RANK`, `LAG`, `SUM() OVER`) to break down default rates, year-over-year shifts, and loss concentration.
4. **Power BI Dashboard:** Exported `loan_clean` to Power BI and built DAX measures (`Default Rate`, `Net Return %`, and a `300+ loans` volume threshold filter so small states/groups don't skew visual rankings).

---

## Key Findings

- **Grade & Term Risk:** Default rates climb from **6.0% (Grade A)** to **33.8% (Grade G)**, but higher interest rates (7.3% up to 21.3%) keep every grade net-profitable (7.2%–13.9% return). Meanwhile, **60-month loans default at 25.3%** compared to **11.1%** for 36-month loans.
- **Borrower Profile:** Borrowers earning under $30K default at **18.7%** (vs. **10.8%** above $100K), and applications missing employment length show the highest tenure default rate at **22.1%**. Higher defaults among verified-income loans (16.8% vs. 12.8%) reflect stricter checks on riskier applicants rather than verification causing defaults.
- **Where Losses Happen:** Debt consolidation drives **54.9% of total principal lost** simply due to volume (~47% of all loans). Small-business loans default at **27.1%** with just a **0.5% net return**—and **60-month small-business loans** are the sole money-loser (**515 loans, 40.0% default, -$266,876 net loss**).

---

## Business Recommendations

1. **Stop or Reprice 60-Month Small-Business Loans:** Cutting this segment avoids **206 defaults** and directly adds **+$266,876** in net profit.
2. **Keep Risk-Based Pricing on Grades E–G:** Blanket-rejecting all Grade E–G loans would avoid 1,135 defaults but wipe out **~$8.2M in net profit** from the 2,803 good loans in those tiers.
3. **Tighten Underwriting on Missing Employment History:** Require manual income/employment verification when `emp_length` is blank (22.1% default rate).

---

## Notes & Limitations

- Based on public **Kaggle LendingClub Loan Data (2007–2011)**; raw CSV is excluded from this repo.
- Returns reflect total payments minus funded principal over the loan's life (not annualized), excluding post-charge-off recoveries and collection fees.

---

## Repo Files

- `sql/lending_club_analysis.sql` — MySQL cleaning view and analysis queries
- `powerbi/Loan_Risk_Dashboard.pbix` — Power BI Desktop report and DAX measures
- `images/` — Dashboard screenshots

---
**Paresh Kondeti** | Data Analyst | [LinkedIn](https://www.linkedin.com/in/sai-paresh-kondeti-371b21238/) | [Email](ksaiparesh@gmail.com)

