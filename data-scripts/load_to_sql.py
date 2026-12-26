import pandas as pd
from sqlalchemy import create_engine, text

engine = create_engine(
    "mssql+pyodbc://localhost\\SQLEXPRESS/EcommerceAnalytics"
    "?driver=ODBC+Driver+18+for+SQL+Server"
    "&trusted_connection=yes&TrustServerCertificate=yes",
    fast_executemany=True,
)

datasets = "../datasets/"

# Clear existing rows, child tables first, so rerunning doesn't duplicate data
with engine.begin() as conn:
    for table in ["reviews", "transactions", "products", "customers"]:
        conn.execute(text(f"DELETE FROM {table}"))

# Load parent tables first, then child tables
for table in ["customers", "products", "transactions", "reviews"]:
    df = pd.read_csv(f"{datasets}{table}.csv")
    df.to_sql(table, engine, if_exists="append", index=False, chunksize=500)
    print(f"Loaded {len(df)} rows into {table}")

print("All tables loaded.")