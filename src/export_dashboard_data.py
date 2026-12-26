from pathlib import Path
import duckdb

REPO_ROOT = Path(__file__).resolve().parent.parent
SQL_DIR = REPO_ROOT / "sql"
CLEAN_FILE = REPO_ROOT / "data" / "processed" / "transactions_clean.parquet"
OUT_DIR = REPO_ROOT / "outputs" / "dashboard_data"

EXPORTS = {
    "monthly_revenue.csv": "08_monthly_revenue.sql",
    "revenue_concentration.csv": "03_revenue_concentration.sql",
    "cohort_retention.csv": "04_cohort_retention.sql",
    "activity_by_decile.csv": "06_inactivity_segments.sql",
    "priority_customers.csv": "07_priority_customers.sql",
}


def read_sql(name):
    return (SQL_DIR / name).read_text().strip().rstrip(";")


def main():
    con = duckdb.connect()
    con.sql(f"CREATE VIEW sales AS SELECT * FROM read_parquet('{CLEAN_FILE.as_posix()}')")
    con.sql(f"CREATE VIEW customer_activity AS {read_sql('05_customer_activity.sql')}")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for csv_name, sql_name in EXPORTS.items():
        df = con.sql(read_sql(sql_name)).df()
        df.to_csv(OUT_DIR / csv_name, index=False)
        print(f"{csv_name:<28} {len(df):>4} rows")


if __name__ == "__main__":
    main()