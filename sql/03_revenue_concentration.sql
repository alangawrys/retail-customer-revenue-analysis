-- Share of net merchandise revenue by customer decile
WITH customer_revenue AS (
    SELECT CustomerID, SUM(Revenue) AS net_revenue
    FROM sales
    WHERE LineType = 'product' AND HasCustomer
    GROUP BY CustomerID
    HAVING SUM(Revenue) > 0
),
ranked AS (
    SELECT net_revenue, NTILE(10) OVER (ORDER BY net_revenue DESC) AS decile
    FROM customer_revenue
)
SELECT
    decile,
    COUNT(*) AS customers,
    ROUND(SUM(net_revenue), 2) AS revenue,
    ROUND(100 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 1) AS pct_of_revenue,
    ROUND(100 * SUM(SUM(net_revenue)) OVER (ORDER BY decile) / SUM(SUM(net_revenue)) OVER (), 1) AS cumulative_pct
FROM ranked
GROUP BY decile
ORDER BY decile;