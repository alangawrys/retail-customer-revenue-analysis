-- Inactivity proxy by revenue decile.
-- overdue = days since last purchase > max(2 x usual gap, 30 days). A proxy, not a reason.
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
    revenue_decile,
    activity_status,
    COUNT(*) AS customers,
    ROUND(SUM(net_revenue), 2) AS revenue
FROM classified
GROUP BY revenue_decile, activity_status
ORDER BY revenue_decile, activity_status;