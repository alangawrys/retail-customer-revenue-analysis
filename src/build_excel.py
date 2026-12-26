from pathlib import Path
import duckdb
import pandas as pd

REPO_ROOT = Path(__file__).resolve().parent.parent
SQL_DIR = REPO_ROOT / "sql"
CLEAN_FILE = REPO_ROOT / "data" / "processed" / "transactions_clean.parquet"
OUT_FILE = REPO_ROOT / "outputs" / "excel" / "retail_customer_analysis_data.xlsx"


def read_sql(name):
    return (SQL_DIR / name).read_text().strip().rstrip(";")


def main():
    con = duckdb.connect()
    con.sql(f"CREATE VIEW sales AS SELECT * FROM read_parquet('{CLEAN_FILE.as_posix()}')")
    con.sql(f"CREATE VIEW customer_activity AS {read_sql('05_customer_activity.sql')}")

    def q(name):
        return con.sql(read_sql(name)).df()

    summary = q("01_headline_metrics.sql").T.reset_index()
    summary.columns = ["Metric", "Value"]
    summary["Metric"] = summary["Metric"].map({
        "lines": "Transaction lines (cleaned)",
        "invoices": "Invoices (incl. cancellations)",
        "customers": "Identified customers",
        "net_revenue_all_lines": "Net revenue, all lines (£)",
        "net_merchandise_revenue": "Net merchandise revenue (£)",
        "cancelled_value": "Value of cancellations (£)",
    })

    concentration = q("03_revenue_concentration.sql")

    retention = q("04_cohort_retention.sql").pivot(index="cohort_month", columns="months_since", values="retention_pct")

    segments = q("06_inactivity_segments.sql")
    segment_counts = segments.pivot(index="revenue_decile", columns="activity_status", values="customers")
    segment_revenue = segments.pivot(index="revenue_decile", columns="activity_status", values="revenue")

    priority = q("07_priority_customers.sql")

    OUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with pd.ExcelWriter(OUT_FILE, engine="openpyxl") as writer:
        summary.to_excel(writer, sheet_name="Summary", index=False)
        concentration.to_excel(writer, sheet_name="Concentration", index=False)
        retention.to_excel(writer, sheet_name="Cohort Retention")
        segment_counts.to_excel(writer, sheet_name="Activity by Decile")
        segment_revenue.to_excel(writer, sheet_name="Activity by Decile", startrow=14)
        priority.to_excel(writer, sheet_name="Priority Customers", index=False)

    print(f"Saved {OUT_FILE.name}")


if __name__ == "__main__":
    main()