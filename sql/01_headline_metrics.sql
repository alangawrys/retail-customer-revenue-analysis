-- Headline figures for the cleaned dataset
SELECT
    COUNT(*) AS lines,
    COUNT(DISTINCT InvoiceNo) AS invoices,
    COUNT(DISTINCT CustomerID) AS customers,
    ROUND(SUM(Revenue), 2) AS net_revenue_all_lines,
    ROUND(SUM(Revenue) FILTER (WHERE LineType = 'product'), 2) AS net_merchandise_revenue,
    ROUND(-SUM(Revenue) FILTER (WHERE IsCancellation), 2) AS cancelled_value
FROM sales;