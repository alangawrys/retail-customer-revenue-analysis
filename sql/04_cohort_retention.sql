-- Monthly cohort retention: share of each cohort purchasing N months after first purchase
WITH purchases AS (
    SELECT DISTINCT
        CustomerID,
        DATE_TRUNC('month', InvoiceDate) AS month
    FROM sales
    WHERE LineType = 'product'
      AND HasCustomer
      AND NOT IsCancellation
      AND InvoiceDate < DATE '2011-12-01'
),
first_month AS (
    SELECT CustomerID, MIN(month) AS cohort_month
    FROM purchases
    GROUP BY CustomerID
),
activity AS (
    SELECT
        f.cohort_month,
        DATE_DIFF('month', f.cohort_month, p.month) AS months_since,
        COUNT(DISTINCT p.CustomerID) AS active_customers
    FROM purchases p
    JOIN first_month f USING (CustomerID)
    GROUP BY f.cohort_month, months_since
)
SELECT
    cohort_month,
    months_since,
    active_customers,
    ROUND(100.0 * active_customers / FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY months_since), 1) AS retention_pct
FROM activity
ORDER BY cohort_month, months_since;