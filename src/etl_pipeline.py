import os
import logging
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

# 1. Configure Logging (tracks pipeline execution with timestamps)
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

def extract_data(raw_dir: str) -> dict:
    """Extract raw CSV files into a dictionary of DataFrames."""
    logging.info("Starting Extraction phase...")
    files = {
        "orders": "olist_orders_dataset.csv",
        "items": "olist_order_items_dataset.csv",
        "customers": "olist_customers_dataset.csv",
        "payments": "olist_order_payments_dataset.csv",
        "reviews": "olist_order_reviews_dataset.csv",
        "products": "olist_products_dataset.csv",
        "sellers": "olist_sellers_dataset.csv",
        "geolocation": "olist_geolocation_dataset.csv",
        "translation": "product_category_name_translation.csv"
    }
    data = {}
    for name, filename in files.items():
        path = os.path.join(raw_dir, filename)
        df = pd.read_csv(path)
        # Data Validation check: ensure file is not empty
        assert len(df) > 0, f"Validation failed: {filename} is empty!"
        data[name] = df
        logging.info(f"Extracted '{name}' ({len(df):,} rows)")
    return data

def transform_data(data: dict) -> dict:
    """Clean, deduplicate, and standardize raw tables."""
    logging.info("Starting Transformation phase...")

    # Clean orders
    orders = data["orders"].drop_duplicates(subset=["order_id"]).copy()
    date_cols = [
        "order_purchase_timestamp", "order_approved_at",
        "order_delivered_carrier_date", "order_delivered_customer_date",
        "order_estimated_delivery_date"
    ]
    for col in date_cols:
        orders[col] = pd.to_datetime(orders[col])

    # Clean products & merge English translations
    products = pd.merge(data["products"], data["translation"], on="product_category_name", how="left")
    products["product_category_name_english"] = products["product_category_name_english"].fillna("unknown")
    for col in ["product_weight_g", "product_length_cm", "product_height_cm", "product_width_cm"]:
        products[col] = products[col].fillna(products[col].median())

    # Deduplicate geolocation by zip code prefix
    geo = (
        data["geolocation"]
        .groupby("geolocation_zip_code_prefix", as_index=False)
        .agg({
            "geolocation_lat": "mean",
            "geolocation_lng": "mean",
            "geolocation_city": "first",
            "geolocation_state": "first"
        })
    )

    # Clean reviews & deduplicate entities
    reviews = data["reviews"].drop_duplicates(subset=["review_id"]).copy()
    reviews["review_comment_title"] = reviews["review_comment_title"].fillna("no_title")
    reviews["review_comment_message"] = reviews["review_comment_message"].fillna("no_comment")

    cleaned = {
        "orders": orders,
        "order_items": data["items"],
        "customers": data["customers"].drop_duplicates(subset=["customer_id"]),
        "payments": data["payments"],
        "reviews": reviews,
        "products": products,
        "sellers": data["sellers"].drop_duplicates(subset=["seller_id"]),
        "geolocation": geo
    }
    logging.info("Transformation phase completed successfully.")
    return cleaned

def load_data(cleaned_data: dict, processed_dir: str):
    """Save clean CSVs and load tables into PostgreSQL."""
    logging.info("Starting Load phase...")
    load_dotenv()
    url = (
        f"postgresql+psycopg2://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}"
        f"@{os.getenv('DB_HOST')}:{os.getenv('DB_PORT')}/{os.getenv('DB_NAME')}"
    )
    engine = create_engine(url)

    for table_name, df in cleaned_data.items():
        df.to_csv(os.path.join(processed_dir, f"{table_name}_clean.csv"), index=False)
        # Use 'append' after truncating or replace staging tables safely
        df.to_sql(f"stg_{table_name}", engine, if_exists="replace", index=False)
        logging.info(f"Loaded 'stg_{table_name}' ({len(df):,} rows) into PostgreSQL.")

if __name__ == "__main__":
    logging.info("=== OLIST ETL PIPELINE STARTED ===")
    raw_tables = extract_data("data/raw")
    clean_tables = transform_data(raw_tables)
    load_data(clean_tables, "data/processed")
    logging.info("=== OLIST ETL PIPELINE FINISHED SUCCESSFULLY ===")
