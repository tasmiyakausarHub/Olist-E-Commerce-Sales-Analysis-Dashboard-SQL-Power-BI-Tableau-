# Olist-E-Commerce-Sales-Analysis-Dashboard-SQL-Power-BI-Tableau-
“SQL-based analysis and interactive dashboard for Olist Brazil e-commerce dataset with insights on revenue, customers, and delivery performance.”
# 📊 Olist E-Commerce Sales Command Center

## 📌 Project Overview
This project analyzes Brazil’s Olist e-commerce dataset (2017–2018) to uncover business insights related to sales performance, customer behavior, delivery efficiency, and revenue trends.

The project combines SQL-based data processing with an interactive dashboard to visualize key metrics.

---

## 🎯 Objectives
- Analyze total revenue and order trends
- Identify top-performing states and cities
- Evaluate delivery performance
- Understand customer behavior and retention
- Perform RFM (Recency, Frequency, Monetary) analysis

---

## 🛠️ Tools & Technologies
- SQL (PostgreSQL)
- Power BI / Tableau (Dashboard)
- Excel (Data handling)

---

## 📂 Dataset
- Customers Data
- Orders Data
- Order Items Data  
(Source: Olist E-commerce Dataset - Brazil)

---

## 🧹 Data Cleaning & Preparation
- Removed duplicates
- Handled missing values using COALESCE
- Standardized city names
- Validated foreign key relationships
- Checked data consistency

---

## 📊 Key Analysis Performed

### 🔹 Revenue Analysis
- Total Revenue Calculation
- Average Order Value (AOV)
- Revenue by State

### 🔹 Customer Analysis
- Unique Customers
- Customer Retention Rate
- RFM Segmentation

### 🔹 Delivery Analysis
- Average Delivery Time
- Delivery Performance by State

### 🔹 Sales Trends
- Monthly Revenue Trends
- Order Volume Analysis

---

## 📈 Dashboard Features
- Total Revenue: R$13.6M
- Total Orders: 99,441
- Customers: 96,096
- Avg Delivery Time: 12.1 days
- Interactive filters (Year, State, Status, Quarter)
- Visuals:
  - Monthly Revenue Trend
  - Order Status Distribution
  - Top States by Revenue
  - Revenue vs Orders
  - Delivery Time Trends

---

## 🧠 Key Insights
- São Paulo (SP) generated the highest revenue
- Peak sales observed during November (seasonal trend)
- Majority of orders are successfully delivered (~97%)
- Delivery time improved over time
- High customer concentration in major urban areas

---

## 📌 SQL Highlights
- Joins (INNER JOIN, LEFT JOIN)
- Aggregations (SUM, AVG, COUNT)
- Window Functions (DENSE_RANK)
- RFM Analysis
- Data Cleaning Queries
- Time-based analysis using EXTRACT

---

## 🚀 How to Run
1. Import dataset into PostgreSQL
2. Run SQL script (`projectsql.sql`)
3. Connect Power BI / Tableau to database
4. Build dashboard visuals

---

## 📸 Dashboard Preview
![Dashboard](dashboard.png)

---

## 📬 Author
**Tasmiya Kausar**
