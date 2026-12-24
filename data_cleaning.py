import os
import pandas as pd

# Output folder automatically ban jayega
os.makedirs("cleaned_data", exist_ok=True)

print("1. Loading raw CSV files...")
orders = pd.read_csv("olist_orders_dataset.csv")
customers = pd.read_csv("olist_customers_dataset.csv")
order_items = pd.read_csv("olist_order_items_dataset.csv")
payments = pd.read_csv("olist_order_payments_dataset.csv")
reviews = pd.read_csv("olist_order_reviews_dataset.csv")
products = pd.read_csv("olist_products_dataset.csv")
translation = pd.read_csv("product_category_name_translation.csv")

print(f"   Orders loaded: {orders.shape[0]} rows")

# ---------------------------------------------------------
# 2. Clean Orders & Create Delivery KPIs
# ---------------------------------------------------------
date_cols = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
]
for col in date_cols:
    orders[col] = pd.to_datetime(orders[col], errors="coerce")

# Sirf delivered orders rakhte hain retention aur delivery analysis ke liye
orders_clean = orders[orders["order_status"] == "delivered"].copy()
orders_clean = orders_clean.dropna(subset=["order_delivered_customer_date"])

# Naye business columns
orders_clean["order_year_month"] = orders_clean["order_purchase_timestamp"].dt.to_period("M").astype(str)
orders_clean["actual_delivery_days"] = (
    orders_clean["order_delivered_customer_date"] - orders_clean["order_purchase_timestamp"]
).dt.days
orders_clean["estimated_delivery_days"] = (
    orders_clean["order_estimated_delivery_date"] - orders_clean["order_purchase_timestamp"]
).dt.days
orders_clean["delivery_delay_days"] = (
    orders_clean["order_delivered_customer_date"] - orders_clean["order_estimated_delivery_date"]
).dt.days
orders_clean["is_late"] = (orders_clean["delivery_delay_days"] > 0).astype(int)

# ---------------------------------------------------------
# 3. Clean Products & Merge English Category Names
# ---------------------------------------------------------
products_clean = products.merge(translation, on="product_category_name", how="left")
products_clean["product_category_name_english"] = (
    products_clean["product_category_name_english"].fillna("unknown")
)
products_clean = products_clean[
    ["product_id", "product_category_name_english", "product_weight_g"]
].rename(columns={"product_category_name_english": "category"})

# ---------------------------------------------------------
# 4. Aggregate Payments, Reviews & Items at Order Level
# ---------------------------------------------------------
payments_agg = (
    payments.groupby("order_id", as_index=False)
    .agg(
        total_payment_value=("payment_value", "sum"),
        payment_installments=("payment_installments", "max"),
        primary_payment_type=("payment_type", "first"),
    )
)

reviews_agg = (
    reviews.sort_values("review_answer_timestamp")
    .drop_duplicates(subset=["order_id"], keep="last")[["order_id", "review_score"]]
)

items_agg = (
    order_items.groupby("order_id", as_index=False)
    .agg(
        total_items=("order_item_id", "count"),
        total_item_price=("price", "sum"),
        total_freight_value=("freight_value", "sum"),
    )
)

# ---------------------------------------------------------
# 5. Build Master Order Table (SQL & Power BI Ready)
# ---------------------------------------------------------
master = (
    orders_clean
    .merge(customers, on="customer_id", how="left")
    .merge(items_agg, on="order_id", how="left")
    .merge(payments_agg, on="order_id", how="left")
    .merge(reviews_agg, on="order_id", how="left")
)

# Save cleaned CSV files
master.to_csv("cleaned_data/cleaned_orders_master.csv", index=False)
order_items.to_csv("cleaned_data/clean_order_items.csv", index=False)
products_clean.to_csv("cleaned_data/clean_products.csv", index=False)
customers.to_csv("cleaned_data/clean_customers.csv", index=False)

# ---------------------------------------------------------
# 6. Quick Summary Print
# ---------------------------------------------------------
print("\nCleaning Complete! Summary:")
print(f"   Delivered Orders (Master): {master.shape[0]} rows, {master.shape[1]} cols")
print(f"   Unique Customers: {master['customer_unique_id'].nunique()}")
print(f"   Total Revenue (Payment): {master['total_payment_value'].sum():,.2f}")
print(f"   Late Delivery %: {master['is_late'].mean() * 100:.2f}%")
print(f"   Avg Review Score: {master['review_score'].mean():.2f}")
print("\nFiles saved inside 'cleaned_data/' folder!")