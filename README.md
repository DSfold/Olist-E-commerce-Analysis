# E-commerce Performance & Customer Retention Analysis (Olist)

## Overview

This project analizes an e-commerce dataset (Olist) to understand business performence, customer retention, and delivery operations.

The main goal was not just to build charts, but to actually see:

* how revenue is growing over time
* if customers are coming back or not
* how delivery performence looks
* where most of the money comes from

Tools used:

* SQL (PostgreSQL)
* Power BI

---

## Dashboard

### Overview

![Overview](images/1_overview.png)

### Retention

![Retention](images/2_retention.png)

### Delivery & Geography

![Delivery](images/3_delivery.png)

---

## Key Insights

* **Revenue Growth:** Revenue grows pretty consistently year over year, showing bussiness expansion.
* **Customer Retention:** Retention drops a lot after first purchase, meaning most customers dont come back.
* **Delivery Performance:** ~92% deliveries are on time, with ~8% delays, which is decent
* **Geographic Concentration:** Large portion of revenue comes from a few states (especially São Paulo).

---

## Dashboard Structure

### 1. Overview

* KPI metrics (Revenue, Orders, AOV)
* Revenue trend over time
* Order distribution

### 2. Customer Retention

* Cohort heatmap
* Tracks how customers behave after first purchase

### 3. Delivery & Geography

* On-time vs late deliveries
* Amount of orders by state (map)
* Top states by revenue

---

## Approach

1. Data exploration
   looked through tables, checked duplicates, nulls etc

2. Data cleaning
   created SQL views for cleaner structure and naming

3. Feature engineering
   built cohort logic (months since first order)
   calculated revenue, AOV, delivery metrics

4. Visualization
   built 3-page dashboard focused on clarity


---

## Data Source

Olist dataset from Kaggle

---


