# Data Quality Log

This log records every data quality issue found in `notebooks/01_inspect_raw.ipynb`, the decision taken for each, and the reason. Row counts come from the raw file (541,909 rows). Some issues overlap, so the final counts removed are reported by the cleaning code.

Principle used throughout: rows that are wrong are removed, and rows that are valid but not merchandise sales are kept and flagged, so each analysis can filter for what it needs.

| # | Issue | Rows | Decision | Reason |
|---|---|---|---|---|
| 1 | Exact duplicate rows | 5,268 | Remove | Identical lines on the same invoice in the same minute are likely double recordings. They total £21,740.98, about 0.22% of the raw sum. |
| 2 | Bad debt adjustments (invoices starting "A", StockCode "B") | 3 | Remove | Accounting entries, not sales. They net to minus £11,062.06. |
| 3 | Negative quantity, not a cancellation, price 0 | 1,336 | Remove | No customer, zero price, and notes such as "damaged" and "thrown away" indicate stock adjustments. |
| 4 | Zero price, positive quantity | 1,179 | Remove | 1,139 have no customer and look like internal stock records. 40 are customer lines at price 0. All add £0 to revenue. |
| 5 | Cancellations (invoices starting "C") | 9,288 | Keep, flag | Needed to report revenue net of cancellations. Every cancellation has a negative quantity. |
| 6 | Non-merchandise codes (postage, carriage, fees, manual, discounts, samples) | 2,909 | Keep, flag | Real charges or credits, but not product purchases. Excluded from merchandise revenue and product analysis. |
| 7 | Gift vouchers (StockCode "gift_0001_xx") | 34 | Keep, flag | A voucher is paid for before any product is chosen. Excluded from merchandise revenue. |
| 8 | Missing CustomerID | 135,080 | Keep | Included in company level totals. Excluded from all customer level metrics, which therefore cover about 75% of rows. |
| 9 | December 2011 is a partial month (9 days) | 25,525 | Keep | Excluded from monthly trends and cohort metrics so it does not appear as a false drop. |

## Documentation discrepancies found

UCI states the dataset has no missing values, but CustomerID and Description both have gaps. UCI describes the cancellation prefix as lowercase "c", but the data uses uppercase "C" only. Invoices starting with "A" are not documented at all.

## Limitations carried forward

Revenue here is gross sales value, not profit, because no cost data exists. The data covers one retailer for about one year, so seasonality cannot be separated from growth. Many customers are wholesalers, so a "customer" may be a business account.

## Cleaning results

`src/clean_data.py` applies the decisions above in order. Because some issues overlap, later steps remove fewer rows than the raw counts suggest.

| Step | Rows removed | Rows remaining |
|---|---|---|
| Raw file | | 541,909 |
| 1. Exact duplicates | 5,268 | 536,641 |
| 2. Bad debt adjustments | 3 | 536,638 |
| 3. Zero or negative UnitPrice (issues 3 and 4) | 2,510 | 534,128 |

Step 3 removes 5 fewer rows than the 2,515 zero price rows found in inspection, because those 5 were duplicates already removed in step 1.

Flags on the 534,128 remaining rows:

| Flag | Rows |
|---|---|
| LineType product | 531,208 |
| LineType non_merchandise | 2,889 |
| LineType voucher | 31 |
| IsCancellation | 9,251 |
| No CustomerID (HasCustomer is False) | 132,564 |

Most rows without a CustomerID are ordinary product lines, so customer level metrics cover about 75% of lines. Description contains only text after cleaning.

Output: `data/processed/transactions_clean.parquet` (not committed; regenerate with `python src/download_data.py` then `python src/clean_data.py`).