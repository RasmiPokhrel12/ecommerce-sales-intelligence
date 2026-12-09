# 🛒 E-Commerce Sales Intelligence & Prediction System

An end-to-end **Data Engineering, Data Analytics, and Machine Learning** portfolio project analyzing ~100,000 real-world e-commerce orders from the **Brazilian E-Commerce Public Dataset by Olist**.

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    A["📦 Raw Data Layer<br/>(9 Kaggle Olist CSV Tables)"] --> B["⚙️ Automated ETL Pipeline<br/>(Python, Pandas, Logging & Schema Validation)"]
    B --> C["🗄️ Operational Database (3NF)<br/>(PostgreSQL with Primary/Foreign Keys & Indexes)"]
    C --> D["⭐ Data Warehouse (Star Schema)<br/>(fact_sales, dim_customers, dim_products, dim_date)"]
    D --> E["📊 Business Intelligence<br/>(Power BI Executive Dashboard & KPIs)"]
    D --> F["🤖 Predictive Modeling<br/>(Scikit-Learn: Delivery Days & Review Risk)"]

    style A fill:#f4f6f9,stroke:#4a6fa5,stroke-width:2px,color:#1a1a1a
    style B fill:#e8f1fa,stroke:#2b5c8f,stroke-width:2px,color:#1a1a1a
    style C fill:#e6f4ea,stroke:#2e7d32,stroke-width:2px,color:#1a1a1a
    style D fill:#fff8e1,stroke:#f57f17,stroke-width:2px,color:#1a1a1a
    style E fill:#f3e5f5,stroke:#6a1b9a,stroke-width:2px,color:#1a1a1a
    style F fill:#ffebee,stroke:#c62828,stroke-width:2px,color:#1a1a1a
```

---

## 🎯 Business Problem & Key Insights Discovered

1. **Delivery Delays Drive 1-Star Reviews:** On-time orders average **4.29 / 5.0 stars**, whereas late deliveries plummet to **2.57 / 5.0 stars**.
2. **Seasonal & Weekday Demand Peaks:** Monthly revenue surged sharply during **November 2017 (Black Friday)**, and **~77% of sales volume** occurs on weekdays rather than weekends.
3. **Top Revenue Categories:** `health_beauty`, `watches_gifts`, and `bed_bath_table` lead marketplace revenue, with São Paulo (`SP`) acting as the top geographic market.
4. **Data Quality Engineering:** Deduplicating `geolocation` zip codes reduced table size by **98%** (from `1,000,163` rows to `19,015` unique zip prefixes), preventing many-to-many join inflation.

---

## 🛠️ Tech Stack

* **Programming & Data Manipulation:** Python 3.14, Pandas, NumPy, Jupyter Notebook
* **Database & Data Warehousing:** PostgreSQL, pgAdmin 4, SQLAlchemy, SQL (CTEs, Window Functions, Star Schema)
* **Data Engineering:** Automated Python ETL Pipeline (`src/etl_pipeline.py`), Logging, Data Validation, `.env` Secret Management
* **Business Intelligence:** Microsoft Power BI Desktop, Matplotlib, Seaborn
* **Machine Learning:** Scikit-Learn (`RandomForestRegressor`, `RandomForestClassifier`)

---

## 📂 Repository Structure

```text
ecommerce-sales-intelligence/
├── images/                  # Dashboard screenshots
├── notebooks/               # Step-by-step exploration, cleaning & ML notebooks
│   ├── 01_python_and_data_intro.ipynb
│   ├── 02_exploratory_data_analysis.ipynb
│   ├── 03_data_cleaning.ipynb
│   ├── 04_load_to_postgres.ipynb
│   └── 05_machine_learning_models.ipynb
├── sql/                     # Relational schema, KPI queries & Star Schema DDL
│   ├── 01_schema_constraints.sql
│   ├── 02_business_kpis.sql
│   └── 03_star_schema_warehouse.sql
├── src/                     # Production-style Python scripts
│   └── etl_pipeline.py
├── olist_dashboard.pbix     # Interactive Power BI report
├── requirements.txt         # Python dependencies
├── .gitignore               # Excludes secrets (.env), venv, and raw data
└── README.md
```

---

## 🤖 Machine Learning Results

* **Model 1 — Delivery Time Prediction (`RandomForestRegressor`):** Trained on `110,171` warehouse records using checkout & product features, achieving a **Mean Absolute Error (MAE) of 5.33 days**.
* **Model 2 — Bad Review Risk Classification (`RandomForestClassifier`):** Built with balanced class weights to flag high-risk orders (1–2 stars), achieving **82.1% Accuracy** and **0.695 ROC-AUC**, confirming delivery duration and late-delivery status as the strongest predictors of customer dissatisfaction.

---

## 🚀 How to Run This Project Locally

1. **Clone the repository:**
   ```bash
  git clone https://github.com
   cd ecommerce-sales-intelligence
   ```
2. **Create and activate a virtual environment:**
   ```bash
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. **Download the dataset:** Download the [Olist Brazilian E-Commerce Dataset from Kaggle](https://kaggle.com) and extract the 9 CSV files into `data/raw/`.
4. **Configure PostgreSQL:** Create a database named `olist_ecommerce` and add a `.env` file in the root directory:
   ```env
   DB_USER=postgres
   DB_PASSWORD=your_password
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=olist_ecommerce
   ```
5. **Run the ETL Pipeline & SQL Scripts:**
   ```bash
   python src/etl_pipeline.py
   ```
   Then execute `sql/01_schema_constraints.sql` and `sql/03_star_schema_warehouse.sql` in pgAdmin 4.

---

## 🔮 Limitations & Future Improvements
* **External Logistics Features:** Incorporating carrier transit weather data and exact Haversine distance between buyer and seller zip codes would improve delivery time $R^2$.
* **NLP Sentiment Analysis:** Adding TF-IDF or transformer embeddings on Portuguese customer review text (`review_comment_message`) could boost bad-review classification recall.
* **Orchestration:** Scheduling `src/etl_pipeline.py` with Apache Airflow or GitHub Actions for automated daily ingestion.
