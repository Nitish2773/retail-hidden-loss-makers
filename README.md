
---

# 🛒 Retail Hidden Loss-Makers

### A Data-Driven Analysis of Products That Secretly Drain Profit — Financial, Pricing & Operations Analytics

[![SQL Server](https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?style=for-the-badge\&logo=microsoftsqlserver\&logoColor=white)](https://www.microsoft.com/en-us/sql-server)
[![T-SQL](https://img.shields.io/badge/T--SQL-CTEs_%26_Window_Functions-CC2927?style=for-the-badge\&logo=microsoftsqlserver\&logoColor=white)](https://learn.microsoft.com/en-us/sql/t-sql/)
[![SSMS](https://img.shields.io/badge/SSMS-SQL_Management_Studio-CC2927?style=for-the-badge\&logo=microsoftsqlserver\&logoColor=white)](https://learn.microsoft.com/en-us/sql/ssms)

---

> **A product generating ₹50L in revenue may still be destroying profit.**
> Heavy discounts, high return rates, and thin margins can quietly turn high-selling products into **hidden loss-makers**.
>
> This project uses **SQL Server and T-SQL analytics queries** to uncover products that look successful on revenue dashboards but actually damage profitability.

---

# 📎 Project Presentation

| Format           | Link                                                     |
| ---------------- | -------------------------------------------------------- |
| 📥 Download PPTX | `presentation/Retail_HiddenLossMakers_Presentation.pptx` |
| 🗄️ SQL Script   | `retail_analysis.sql`                                    |

---

# 📌 Table of Contents

* Project Overview
* Key Findings
* Dataset
* Project Structure
* Methodology
* Query Results
* Recommendations
* How to Run
* Tech Stack
* Limitations
* Author

---

# 🎯 Project Overview

Retail businesses often focus heavily on **revenue growth**, but revenue alone does not guarantee profitability.

A product may:

* Sell at high volume
* Receive heavy promotional discounts
* Have frequent customer returns

When these factors combine, a seemingly successful product becomes a **Hidden Loss-Maker**.

This project analyzes a **~10,000 row retail transactions dataset** using **SQL Server (T-SQL)** to identify such products through **7 analytical SQL queries** covering:

* profitability
* discounts
* return rates
* customer value
* seasonal trends

---

# 📊 Dataset

| Dataset                   | Source | Rows  | Categories | Products |
| ------------------------- | ------ | ----- | ---------- | -------- |
| Sample Superstore Dataset | Kaggle | 9,994 | 3          | ~1,800   |

Key fields used:

```
Order ID
Customer ID
Product ID
Order Date
Sales
Profit
Discount
Quantity
Category
Sub-Category
Region
```

Additional tables were created for **normalized relational analysis**:

```
transactions
products
customers
returns
```

---

# 🔍 Key Findings

## 🔴 Revenue vs Profit Gap

Several **high-revenue products generated negative margins**.

Example:

| Product                   | Revenue | Margin |
| ------------------------- | ------- | ------ |
| Cisco TelePresence System | $22K    | -8%    |
| Lexmark MX611 Printer     | $16K    | -27%   |
| Cubify CubeX Printer      | $11K    | -80%   |

These products inflate **sales dashboards while destroying profit.**

---

## 🟠 Discount Erosion

Discount analysis revealed that **heavy promotions significantly reduce margins**.

Some product categories experience **average discounts exceeding their base margin**, meaning every sale generates minimal or negative profit.

---

## 🟡 Return Revenue Destruction

Simulated return analysis showed that **returns significantly impact realized revenue**.

Products with higher return frequency show:

* increased operational costs
* reduced realized revenue
* lower net profitability

---

## 🩵 Hidden Loss-Maker Composite Score

A composite risk score combining:

* Discount rate
* Return rate
* Profit margin

identified **20+ products classified as HIGH RISK**.

These products simultaneously:

* receive heavy discounts
* experience low margins
* show return activity

They represent the **highest priority candidates for pricing review.**

---

# ⭐ Category Profitability

| Rank     | Category        | Observation                             |
| -------- | --------------- | --------------------------------------- |
| 🥇 Best  | Technology      | Highest revenue and strong margins      |
| 🥈 Mid   | Office Supplies | Moderate margins                        |
| 🥉 Worst | Furniture       | Lowest margins and higher risk products |

This indicates that **uniform discount strategies across categories are ineffective.**

---

# 📁 Project Structure

```
retail_hidden_loss_makers/

retail_analysis.sql
README.md

outputs/
 ├ query1_revenue_vs_profit.pdf
 ├ query2_discount_damage.pdf
 ├ query3_return_rates.pdf
 ├ query4_category_pl.pdf
 ├ query5_customer_profitability.pdf
 ├ query6_seasonal_patterns.pdf
 └ query7_composite_score_chart.pdf

presentation/
 └ Retail_HiddenLossMakers_Presentation.pptx
```

---

# 🔬 Methodology

The analysis uses **three risk dimensions** to evaluate each product.

### 1️⃣ Discount Risk

Higher discounts increase risk.

```
disc_score = AVG(discount_pct) / max_discount
```

---

### 2️⃣ Return Risk

Products with higher return rates receive higher risk scores.

```
ret_score =
SUM(return_qty) / SUM(quantity)
```

---

### 3️⃣ Margin Risk

Lower margins correspond to higher risk.

```
marg_score =
1 − margin
```

---

### Composite Score

```
composite_score =
(disc_score + ret_score + marg_score) / 3
```

Products are classified as:

| Score | Risk      |
| ----- | --------- |
| > 60  | HIGH RISK |
| 35-60 | MEDIUM    |
| < 35  | LOW       |

---

# 📈 Query Results

The project contains **7 analytical SQL queries**.

| Query   | Purpose                           |
| ------- | --------------------------------- |
| Query 1 | Revenue vs Profit Gap             |
| Query 2 | Discount Damage                   |
| Query 3 | Return Rate Analysis              |
| Query 4 | Category Profitability            |
| Query 5 | Customer Profit Ranking           |
| Query 6 | Seasonal Margin Trends            |
| Query 7 | Composite Hidden Loss-Maker Score |

Query techniques used:

* JOINs
* Aggregations
* Window Functions (`RANK`, `LAG`)
* CTE pipelines
* Conditional aggregation
* CASE expressions

---

# 💡 Recommendations

### 1️⃣ Pricing Floors

Define minimum margin thresholds per category.

---

### 2️⃣ Discount Caps

Limit promotions so discounts **cannot exceed category margins.**

---

### 3️⃣ Product Quality Review

High return products should be audited for:

* product quality
* inaccurate descriptions
* logistics damage

---

### 4️⃣ Strategic Product Review

High-risk products should be:

* repriced
* promoted less
* renegotiated with suppliers
* or discontinued.

---

# ▶️ How to Run

### Requirements

* SQL Server
* SQL Server Management Studio (SSMS)

### Steps

1️⃣ Import Superstore CSV into SQL Server
2️⃣ Create normalized tables
3️⃣ Run `retail_analysis.sql`
4️⃣ Execute queries sequentially (1 → 7)

---

# 🛠️ Tech Stack

| Tool             | Purpose                    |
| ---------------- | -------------------------- |
| SQL Server       | Database engine            |
| T-SQL            | Data analysis              |
| SSMS             | Query execution            |
| CTEs             | Multi-stage calculations   |
| Window Functions | Ranking and trend analysis |

---

# ⚠️ Limitations

* Dataset is static snapshot
* Return data simulated
* Logistics costs not included
* Composite score uses equal weights

---

# 🚀 Future Scope

* Power BI dashboard
* Predictive loss-maker classification
* Supplier risk analysis
* Discount A/B testing framework

---

# 👤 Author

**Sri Nitish Kamisetti**

B.Tech Computer Science Engineering

GitHub:
[https://github.com/Nitish2773](https://github.com/Nitish2773)

LinkedIn:
[https://www.linkedin.com/in/sri-nitish-kamisetti/](https://www.linkedin.com/in/sri-nitish-kamisetti/)

Email:
[nitishkamisetti123@gmail.com](mailto:nitishkamisetti123@gmail.com)

---

# ⭐ If this project helped you, consider giving it a star.

---