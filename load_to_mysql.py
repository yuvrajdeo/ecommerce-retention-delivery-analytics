import pandas as pd
from sqlalchemy import create_engine
from urllib.parse import quote_plus

# Apna MySQL password yahan daalo
password = quote_plus("your password")

engine = create_engine(f"mysql+pymysql://root:{your password}@localhost:3306/olist_db")

files = {
    "cleaned_orders_master": "cleaned_data/cleaned_orders_master.csv",
    "clean_order_items": "cleaned_data/clean_order_items.csv",
    "clean_products": "cleaned_data/clean_products.csv",
    "clean_customers": "cleaned_data/clean_customers.csv",
}

for table_name, file_path in files.items():
    print(f"Loading {table_name}...")
    df = pd.read_csv(file_path)
    df.to_sql(
        name=table_name,
        con=engine,
        if_exists="replace",
        index=False,
        chunksize=5000,
    )
    print(f"   Done! {len(df)} rows loaded into '{table_name}'.")

print("\nAll 4 tables loaded successfully into MySQL (olist_db)!")