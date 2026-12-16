SELECT COUNT(*) AS total_loans,
       SUM(defaulted) AS defaults,
       ROUND(AVG(defaulted) * 100, 2) AS default_rate_pct,
       SUM(funded_amnt) AS total_funded,
       SUM(principal_lost) AS principal_lost,
       SUM(net_profit) AS net_profit
FROM loan_clean;

SELECT grade,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       ROUND(AVG(int_rate), 1) AS avg_interest_rate,
       ROUND(SUM(net_profit) / SUM(funded_amnt) * 100, 1) AS return_pct
FROM loan_clean
GROUP BY grade
ORDER BY grade;

SELECT term,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       ROUND(AVG(int_rate), 1) AS avg_interest_rate,
       ROUND(SUM(net_profit) / SUM(funded_amnt) * 100, 1) AS return_pct
FROM loan_clean
GROUP BY term
ORDER BY term;

SELECT verification_status,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       ROUND(AVG(int_rate), 1) AS avg_interest_rate,
       ROUND(SUM(net_profit) / SUM(funded_amnt) * 100, 1) AS return_pct
FROM loan_clean
GROUP BY verification_status
ORDER BY verification_status;

SELECT purpose,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       ROUND(AVG(int_rate), 1) AS avg_interest_rate,
       ROUND(SUM(net_profit) / SUM(funded_amnt) * 100, 1) AS return_pct
FROM loan_clean
GROUP BY purpose
ORDER BY purpose;

SELECT addr_state,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct
FROM loan_clean
GROUP BY addr_state
HAVING COUNT(*) >= 300
ORDER BY default_rate_pct DESC
LIMIT 10;

SELECT purpose, term,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       SUM(net_profit) AS net_profit,
       ROUND(SUM(net_profit) / SUM(funded_amnt) * 100, 1) AS return_pct
FROM loan_clean
GROUP BY purpose, term
HAVING COUNT(*) >= 100
ORDER BY net_profit
LIMIT 5;

SELECT CASE WHEN purpose = 'small_business' AND term = '60 months'
            THEN 'Rejected' ELSE 'Kept' END AS policy_group,
       COUNT(*) AS loans,
       SUM(defaulted) AS defaults,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct,
       SUM(net_profit) AS net_profit
FROM loan_clean
GROUP BY policy_group;

WITH loss_by_purpose AS (
    SELECT purpose, SUM(principal_lost) AS lost
    FROM loan_clean
    GROUP BY purpose
)
SELECT purpose,
       lost,
       ROUND(lost / SUM(lost) OVER () * 100, 1) AS pct_of_total_loss,
       RANK() OVER (ORDER BY lost DESC) AS loss_rank
FROM loss_by_purpose
ORDER BY loss_rank;

WITH yearly AS (
    SELECT issue_year, ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct
    FROM loan_clean
    GROUP BY issue_year
)
SELECT issue_year,
       default_rate_pct,
       LAG(default_rate_pct) OVER (ORDER BY issue_year) AS prev_year_rate,
       ROUND(default_rate_pct - LAG(default_rate_pct) OVER (ORDER BY issue_year), 1) AS change_pts
FROM yearly
ORDER BY issue_year;

WITH segments AS (
    SELECT purpose, grade,
           COUNT(*) AS loans,
           ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct
    FROM loan_clean
    GROUP BY purpose, grade
    HAVING COUNT(*) >= 100
)
SELECT purpose, grade, loans, default_rate_pct,
       RANK() OVER (ORDER BY default_rate_pct DESC) AS risk_rank
FROM segments
ORDER BY risk_rank
LIMIT 5;

SELECT grade,
       ROUND(AVG(CASE WHEN term = '36 months' THEN defaulted END) * 100, 1) AS default_36m,
       ROUND(AVG(CASE WHEN term = '60 months' THEN defaulted END) * 100, 1) AS default_60m
FROM loan_clean
GROUP BY grade
ORDER BY grade;

SELECT purpose,
       COUNT(*) AS loans,
       ROUND(AVG(defaulted) * 100, 1) AS default_rate_pct
FROM loan_clean
GROUP BY purpose
HAVING AVG(defaulted) > (SELECT AVG(defaulted) FROM loan_clean)
ORDER BY default_rate_pct DESC;

CREATE TABLE grade_tier (grade CHAR(1), risk_tier VARCHAR(10));
INSERT INTO grade_tier VALUES
  ('A','Low'), ('B','Low'), ('C','Medium'), ('D','Medium'),
  ('E','High'), ('F','High'), ('G','High');

SELECT t.risk_tier,
       COUNT(*) AS loans,
       ROUND(AVG(l.defaulted) * 100, 1) AS default_rate_pct,
       ROUND(SUM(l.net_profit) / SUM(l.funded_amnt) * 100, 1) AS return_pct
FROM loan_clean l
JOIN grade_tier t ON l.grade = t.grade
GROUP BY t.risk_tier
ORDER BY default_rate_pct;

USE lending_club;
SELECT * FROM loan_clean;