# E-Commerce Sales, Retention & Delivery Performance Analysis

<img width="885" height="514" alt="Code_Generated_Image" src="https://github.com/user-attachments/assets/25c8104d-653c-4822-9e1c-cab0ba669426" />

## Project Overview
An end-to-end Data Analytics project built on the **Olist Brazilian E-Commerce dataset** (99,441 raw orders, 2016–2018) from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) to analyze revenue drivers, customer retention, payment preferences, and the impact of late deliveries on customer satisfaction.

## Tech Stack
- **Python (Pandas, SQLAlchemy, PyMySQL):** Data cleaning, ETL pipeline, feature engineering (`actual_delivery_days`, `delivery_delay_days`, `is_late`), and automated loading into MySQL
- **MySQL 8.0:** Business analysis using CTEs, Window Functions (`LAG`, `NTILE`), Joins, and RFM customer segmentation
- **Power BI Desktop:** Star Schema modeling, dedicated `_Measures` table with custom DAX KPIs, interactive slicers, and executive dashboard design

## Repository Files
- `data_cleaning.py` — Cleans raw CSVs, handles missing values/duplicates, merges English category translations, and builds order-level KPIs
- `load_to_mysql.py` — Bulk-loads cleaned tables into MySQL (`olist_db`)
- `analysis_queries.sql` — 6 SQL queries covering MoM revenue growth, Repeat Customer Rate, RFM segmentation, Late Delivery impact, Top Categories/States, and Payment analysis
- `ecommerce_dashboard.pbix` — Interactive Power BI report
- `Code_Generated_Image.png` — Preview screenshot of the dashboard

## Key Insights
- **Overall Performance:** `15.42M` total payment revenue across `96,470` delivered orders (`159.85` AOV) and `93,350` unique customers.
- **Late Delivery Impact:** `6.77%` of delivered orders arrived late. Late deliveries caused average review scores to drop by **2.02 stars** (`4.29` on-time vs. `2.27` late).
- **Highest Late-Delivery States:** **AL (`21.41%`)**, **MA (`17.43%`)**, **SE (`15.22%`)**, **PI (`13.87%`)**, and **CE (`13.76%`)**.
- **Top Product Categories (Revenue):** `health_beauty` (`1.26M`), `watches_gifts` (`1.21M`), `bed_bath_table` (`1.04M`), `sports_leisure` (`0.99M`), and `computers_accessories` (`0.91M`).
- **Payment Breakdown:** **Credit Card** dominates with `12.12M` (**78.6%** share, `165.56` AOV, avg `3.5` installments), followed by **Boleto** (`2.77M`, `17.96%`), **Voucher** (`0.32M`, `2.09%`), and **Debit Card** (`0.21M`, `1.35%`).

## Business Recommendations
1. **Fix Regional Logistics Bottlenecks:** Review courier SLAs and add regional fulfillment options for **AL, MA, and SE** to cut late deliveries and protect customer ratings.
2. **Improve Customer Retention:** Re-engage high-value at-risk segments (from SQL RFM analysis) with targeted post-delivery offers and loyalty incentives.
3. **Leverage Credit Card Installments:** Expand installment/EMI promotions across top categories (`health_beauty`, `watches_gifts`, `bed_bath_table`) to lift AOV further.
