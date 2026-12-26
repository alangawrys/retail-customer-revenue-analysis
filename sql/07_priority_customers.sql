-- Priority outreach list: overdue customers in the top 20% by net merchandise revenue.
-- Uses the same decile and overdue rules as 06_inactivity_segments.sql.
WITH classified AS (
    SELECT *,
        NTILE(10) OVER (ORDER BY net_revenue DESC) AS revenue_decile,
        CASE
            WHEN purchase_days = 1 THEN 'single_purchase'
            WHEN days_since_last > GREATEST(2 * avg_gap_days, 30) THEN 'overdue'
            ELSE 'active'
        END AS activity_status
    FROM customer_activity
)
SELECT
    CustomerID,
    revenue_decile,
    net_revenue,
    purchase_days,
    last_purchase,
    days_since_last,
    avg_gap_days,
    ROUND(days_since_last / avg_gap_days, 1) AS times_usual_gap
FROM classified
WHERE activity_status = 'overdue'
  AND revenue_decile <= 2
ORDER BY net_revenue DESC;