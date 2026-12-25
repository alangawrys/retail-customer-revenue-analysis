-- Net merchandise revenue and order count per identified customer
SELECT
    CustomerID,
    ROUND(SUM(Revenue), 2) AS net_revenue,
    COUNT(DISTINCT InvoiceNo) FILTER (WHERE NOT IsCancellation) AS orders
FROM sales
WHERE LineType = 'product'
  AND HasCustomer
GROUP BY CustomerID
ORDER BY net_revenue DESC
LIMIT 10;