-- One row per identified customer: purchase history facts for the inactivity proxy
WITH customer AS (
    SELECT
        CustomerID,
        MIN(InvoiceDate) FILTER (WHERE NOT IsCancellation) AS first_purchase,
        MAX(InvoiceDate) FILTER (WHERE NOT IsCancellation) AS last_purchase,
        COUNT(DISTINCT CAST(InvoiceDate AS DATE)) FILTER (WHERE NOT IsCancellation) AS purchase_days,
        SUM(Revenue) AS net_revenue
    FROM sales
    WHERE LineType = 'product' AND HasCustomer
    GROUP BY CustomerID
)
SELECT
    CustomerID,
    purchase_days,
    ROUND(net_revenue, 2) AS net_revenue,
    CAST(first_purchase AS DATE) AS first_purchase,
    CAST(last_purchase AS DATE) AS last_purchase,
    DATE_DIFF('day', CAST(last_purchase AS DATE), DATE '2011-12-10') AS days_since_last,
    CASE WHEN purchase_days >= 2
         THEN ROUND(DATE_DIFF('day', CAST(first_purchase AS DATE), CAST(last_purchase AS DATE)) / (purchase_days - 1), 1)
    END                                                         
AS avg_gap_days
FROM customer
WHERE net_revenue > 0
ORDER BY net_revenue DESC;