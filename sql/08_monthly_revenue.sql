-- Net merchandise revenue and active customers by month (December 2011 is a partial month)
SELECT
    DATE_TRUNC('month', InvoiceDate) AS month,
    ROUND(SUM(Revenue), 2) AS net_revenue,
    COUNT(DISTINCT CustomerID) FILTER (WHERE NOT IsCancellation) AS active_customers,
    COUNT(DISTINCT InvoiceNo)  FILTER (WHERE NOT IsCancellation) AS orders,
    DATE_TRUNC('month', InvoiceDate) = DATE '2011-12-01' AS is_partial_month
FROM sales
WHERE LineType = 'product'
GROUP BY month
ORDER BY month;