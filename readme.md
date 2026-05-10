#  Customer Behaviour Analysis using Python, SQL & Power BI

##  Brief Summary
An end-to-end customer behaviour analysis project using Python (Pandas), MySQL, and Power BI to analyze purchasing patterns, customer loyalty, spending behaviour, and subscription-based insights.

---

# Table of Contents
- [Overview](#overview)
- [Problem Statement](#problem-statement)
- [Dataset Information](#dataset-information)
- [Tools & Technologies Used](#tools--technologies-used)
- [Methodology](#methodology)
  - [Data Understanding & Cleaning using Pandas](#data-understanding--cleaning-using-pandas)
  - [SQL Business Analysis](#sql-business-analysis)
- [Key Business Insights](#key-business-insights)
- [Dashboard / Output](#dashboard--output)
- [How to Run This Project](#how-to-run-this-project)
- [Results & Conclusion](#results--conclusion)
- [Future Work](#future-work)
- [Author](#author)

---

# Overview

This project focuses on analyzing customer purchasing behaviour using transactional retail data. The workflow includes data understanding and cleaning using Pandas in Jupyter Notebook, business analysis using MySQL, and dashboard visualization using Power BI.

The project helps in understanding:
- Customer spending behaviour
- Purchase frequency trends
- Customer loyalty patterns
- Subscription-based spending
- Revenue generation across customer groups

---

# Problem Statement

Businesses often struggle to identify customer purchasing patterns, loyal customers, and spending trends from raw transactional data.

The objective of this project is to:
- Analyze customer purchase behaviour
- Identify high-value customers
- Study loyalty and subscription behaviour
- Understand spending trends across demographics
- Generate business insights for decision-making

---

#  Dataset Information

The dataset contains customer transactional and behavioural information such as:

- Customer ID
- Age
- Gender
- Item Purchased
- Category
- Purchase Amount
- Review Rating
- Previous Purchases
- Subscription Status
- Shipping Type
- Payment Method
- Purchase Frequency

###  Dataset Size
- Rows: 3900
- Columns: 18+

---

#  Tools & Technologies Used

- Python
- Pandas
- NumPy
- MySQL
- Power BI
- VS Code
- Jupyter Notebook

---

#  Methodology

# 📌 Data Understanding & Cleaning using Pandas

## 🔹 Import Libraries & Load Dataset

```python
import pandas as pd
import numpy as np

df = pd.read_csv("dataset.csv")
```

### ✔ Work Done
- Loaded dataset using Pandas
- Displayed sample records using `head()`

---

## 🔹 Dataset Structure Analysis

```python
df.info()
```

### ✔ Work Done
- Checked total rows and columns
- Identified data types
- Verified non-null values

###  Observation
- Dataset contains 3900 rows and multiple behavioural features.

---

## 🔹 Column Standardization

```python
df.columns = df.columns.str.lower()
df.columns = df.columns.str.replace(" ","_")
```

### ✔ Work Done
- Converted column names to lowercase
- Replaced spaces with underscores for readability

---

## 🔹 Column Renaming

```python
df = df.rename(columns={'purchase_amount_(usd)':'purchase_amount'})
```

### ✔ Work Done
- Renamed complex column names for easier analysis

---

## 🔹 Missing Value Treatment

```python
df.isnull().sum()

df["review_rating"] = df.groupby("category")["review_rating"].transform(lambda x:x.fillna(x.median()))
```

### ✔ Work Done
- Identified missing values
- Filled null review ratings using category-wise median

###  Observation
- Around 20 missing values were detected and treated logically.

---

## 🔹 Empty String Validation

```python
df.astype(str).map(lambda x: x.strip()=="").sum()
```

### ✔ Work Done
- Checked hidden empty values not detected as NULL

---

## 🔹 Duplicate Check

```python
df.duplicated().sum()
df["customer_id"].duplicated().sum()
```

### ✔ Work Done
- Checked duplicate records
- Verified uniqueness of customer_id

---

## 🔹 Feature Engineering (Age Group)

```python
bins= [0,18,40,60,100]
labels=['teen','young','mature','senior']

df['age_group']= pd.cut(df['age'],bins=bins,labels=labels)
```

### ✔ Work Done
- Converted age into categorical groups for segmentation

###  Observation
- Helps analyze behaviour across different age groups.

---

## 🔹 Data Consistency Check

```python
(df['discount_applied'] == df['promo_code_used']).all()
```

### ✔ Work Done
- Verified whether both columns contain identical information

---

## 🔹 Remove Redundant Column

```python
df = df.drop('promo_code_used',axis=1)
```

### ✔ Work Done
- Removed redundant column to simplify dataset

---

## 🔹 Statistical Summary

```python
df.describe()
```

###  Key Statistical Insights

#### Age
- Majority customers are middle-aged.

#### Purchase Amount
- Mean ≈ Median indicates near-normal spending distribution.

#### Review Rating
- Customers generally provide moderate to good ratings.

#### Previous Purchases
- Customers show moderate loyalty behaviour.

#### Purchase Frequency
- Monthly buyers are common based on median purchase frequency.

---

#  SQL Business Analysis

## 🔹 Database Connection

The cleaned dataset was connected from Jupyter Notebook (VS Code environment) to MySQL for business-level analysis.

### ✔ Work Done
- Created MySQL database
- Imported cleaned dataset
- Executed SQL queries for business insights

---

## 🔹 Database Creation

```sql
create database cust_analysis;
use cust_analysis;
```

---

## 🔹 Revenue Analysis by Gender

```sql
select gender,sum(purchase_amount) as revenue 
from sales_data 
group by gender;
```

### Insight
- Helped identify which gender contributes more to overall revenue.

---

## 🔹 High Spending Customers with Discount

```sql
select customer_id , discount_applied, purchase_amount 
from sales_data
where discount_applied ='yes' 
and purchase_amount >= (
select Avg(purchase_amount) from sales_data);
```

### Insight
- Identified customers spending above average while using discounts.

---

## 🔹 Top Rated Purchased Items

```sql
select item_purchased ,
ROUND(Avg(review_rating ),2) as avg_rating 
from sales_data
group by item_purchased 
order by avg_rating desc
limit 5;
```

### Insight
- Identified products receiving highest customer satisfaction.

---

## 🔹 Shipping Type Analysis

```sql
select shipping_type, 
round(avg(purchase_amount),2) 
from sales_data
where shipping_type in ("Standard" , "Express")
group by shipping_type;
```

###  Insight
- Compared customer spending behaviour across shipping methods.

---

## 🔹 Subscription Status Analysis

```sql
select subscription_status, 
count(customer_id) as tot_customers,
round(Avg(purchase_amount),2) as avg_spend
from sales_data
group by subscription_status;
```

###  Insight
- Subscription customers generally show stronger purchasing behaviour.

---

## 🔹 Discount Usage Rate by Product

```sql
select item_purchased,
round(100*sum(case when discount_applied = 'Yes' then 1 else 0 end)/count(*),2) as discount_rate
from sales_data
group by item_purchased
order by discount_rate desc
limit 5;
```

###  Insight
- Identified products with highest dependency on discounts.

---

## 🔹 Customer Segmentation

```sql
with customer_type as (
select customer_id, previous_purchases, 
case when previous_purchases =1 then "New"
     when previous_purchases between 2 and 10 then "Returning"
     else "Loyal"
     end as customer_segment
from sales_data)

select customer_segment, count(*) as "Number of Customers"
from customer_type
group by customer_segment;
```

### Insight
- Customers were segmented into New, Returning, and Loyal categories.

---

## 🔹 Repeat Buyer Analysis

```sql
select subscription_status,
count(customer_id) as repeat_buyers 
from sales_data
where previous_purchases>5
group by subscription_status;
```

###  Insight
- Subscription users contribute significantly to repeat purchases.

---

## 🔹 Revenue by Age Group

```sql
select age_group, 
sum(purchase_amount) as tot_revenue
from sales_data
group by age_group
order by tot_revenue desc;
```

###  Insight
- Mature and young age groups contribute most to total revenue.

---

# Key Business Insights

- Middle-aged customers form the major customer base.
- Spending behaviour is relatively stable across customers.
- Subscription customers tend to make repeat purchases.
- Loyal customers contribute significantly to overall revenue.
- Monthly purchasing behaviour is common among active users.
- Discount usage strongly impacts certain product categories.
- Customer segmentation helps identify valuable customer groups.

---

# Dashboard / Output
The Power BI dashboard includes:
- Customer Overview KPIs
- Revenue Analysis
- Purchase Behaviour Trends
- Subscription Analysis
- Age Group Segmentation
- Repeat Purchase Insights
- Discount Analysis

---

##  SQL
- Create database in MySQL
- Import cleaned dataset
- Run SQL business queries

---

## Power BI
- Connect Power BI with SQL or cleaned dataset
- Build visualizations and dashboard

---
#  Power BI Dashboard

An interactive Power BI dashboard was created to analyze customer purchasing behaviour, revenue trends, customer segmentation, and repeat purchase patterns.
## Dashboard Preview
![Dashboard](Dashboard.png)
---

##  Dashboard Features

### ✔ KPI Cards
The dashboard includes important business KPIs such as:
- Total Customers → 3.9K
- Average Purchase Amount → $59.76
- Average Review Rating → 3.75

These KPIs provide a quick overview of customer activity and overall business performance.

---

## ✔ Interactive Filters & Navigation
Interactive slicers were added for dynamic analysis based on:
- Season
- Gender
- Shipping Type
- Age Group

A Home Button was also added to improve dashboard navigation and user experience.

---

## ✔ Visualizations Included

###  Revenue by Category
- Clothing generated the highest revenue (~104K).
- Accessories contributed the second highest revenue.

### Revenue by Age Group
- Young and mature customers contributed most of the revenue.
- Teen customers showed the lowest purchasing activity.

###  Subscription Status Analysis
- Around 73% customers were non-subscribed.
- Subscription customers represented a smaller but valuable segment.

###  Repeat Purchases by Category
- Clothing category had the highest repeat purchases.
- Outerwear showed the lowest repeat purchase count.

###  Customer Distribution by Age Group & Category
- Young and mature customers dominated most product categories.
- Accessories and Clothing were the most purchased categories.

---

## ✔ DAX Measures Created
Custom DAX measures were created for:
- Total Customers
- Average Purchase Amount
- Average Review Rating
- Revenue Calculations
- Repeat Purchase Analysis

---

##  Business Insights from Dashboard

- Clothing category is the primary revenue driver.
- Young and mature customers are the most valuable customer groups.
- Repeat purchases indicate strong customer preference for clothing products.
- Subscription users represent an opportunity for targeted retention strategies.
- Seasonal and shipping filters help identify customer buying behaviour dynamically.

---

##  Business Value

This dashboard helps businesses:
- Monitor customer purchasing behaviour
- Track revenue trends across categories
- Identify high-value customer groups
- Analyze repeat purchasing patterns
- Support data-driven business decisions

#  How to Run This Project

##  Python Environment
1. Open project in VS Code
2. Run Jupyter Notebook
3. Install required libraries:

```bash
pip install pandas numpy
```

4. Execute notebook cells sequentially

---
#  Results & Conclusion

This project successfully transformed raw transactional customer data into meaningful business insights using Python, MySQL, and Power BI.

The analysis revealed:
- Customer purchasing behaviour
- Revenue contribution patterns
- Loyalty behaviour
- Subscription-based customer trends
- Spending frequency insights

The project demonstrates a complete end-to-end analytics workflow from data cleaning to business intelligence reporting.

---

#  Future Work

- Add machine learning models for customer prediction
- Perform customer churn analysis
- Build automated reporting pipeline
- Deploy dashboard online

---

#  Author

Hitesh  
Master's in Statistics & Operational Research  
Skills: Python, SQL, Power BI, Excel
