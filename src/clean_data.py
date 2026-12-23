from pathlib import Path
import pandas as pd

REPO_ROOT = Path(__file__).resolve().parent.parent
RAW_FILE = REPO_ROOT / "data" / "raw" / "Online Retail.xlsx"
OUT_FILE = REPO_ROOT / "data" / "processed" / "transactions_clean.parquet"


def report(step, before, after):
    print(f"{step:<40} removed {before - after:>7,}   remaining {after:>9,}")


def main():
    df = pd.read_excel(RAW_FILE, dtype={"InvoiceNo": str, "StockCode": str, "CustomerID": str},)
    print(f"Loaded {len(df):,} rows")

    # step 1: exact duplicates (log issue 1)
    before = len(df)
    df = df.drop_duplicates()
    report("1. Exact duplicates", before, len(df))

    # step 2: bad debt adjustments (log issue 2)
    before = len(df)
    df = df[~df["InvoiceNo"].str.startswith("A", na=False)]
    report("2. Bad debt adjustments (A invoices)", before, len(df))

    # step 3: zero or negative prices (log issues 3 and 4)
    before = len(df)
    df = df[df["UnitPrice"] > 0]
    report("3. Zero or negative UnitPrice", before, len(df))


    # flags: kept rows that need different treatment (log issues 5 to 9)
    NON_MERCH = ["POST", "DOT", "M", "m", "C2", "D", "S", "BANK CHARGES", "AMAZONFEE", "CRUK"]

    df["IsCancellation"] = df["InvoiceNo"].str.startswith("C")
    df["HasCustomer"] = df["CustomerID"].notna()
    df["LineType"] = "product"
    df.loc[df["StockCode"].isin(NON_MERCH), "LineType"] = "non_merchandise"
    df.loc[df["StockCode"].str.startswith("gift"), "LineType"] = "voucher"
    df["Revenue"] = df["Quantity"] * df["UnitPrice"]

    print()
    print(df["LineType"].value_counts())
    print("Cancellation lines:", df["IsCancellation"].sum())
    print("Lines without CustomerID:", (~df["HasCustomer"]).sum())


    OUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    df.to_parquet(OUT_FILE, index=False)
    size_mb = OUT_FILE.stat().st_size / 1_000_000
    print(f"\nSaved {len(df):,} rows to {OUT_FILE.name} ({size_mb:.1f} MB)")


if __name__ == "__main__":
    main()