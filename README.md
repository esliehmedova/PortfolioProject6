# Olist E-commerce Analysis (SQL + Tableau)

A practice project where I answered **12 real business questions** about a Brazilian e-commerce company using **MySQL**, and visualized the answers in **Tableau** for a non-technical audience.

📊 **Interactive dashboards:** [Tableau Public link](PASTE-YOUR-TABLEAU-LINK-HERE)

---

## About the project

I wanted more practice with advanced SQL, so I used a large, real dataset and asked Claude (AI) to act like my manager and give me business questions from different "teams" (Finance, Marketing, Operations, Sales…).

I answered each question myself, then compared my answers with AI feedback, found my mistakes and corrected them. This repository contains **both** versions:

- my original working file, with all my attempts, and
- the final, corrected queries.

## Dataset

**Brazilian E-Commerce Public Dataset by Olist** (Kaggle): ~100,000 orders from 2016–2018 across 9 related tables (orders, order items, payments, reviews, customers, sellers, products, category translation, geolocation).

🔗 https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The raw CSV files are **not included** in this repository because of their size. Download them from Kaggle to reproduce the project.

## Files

| File | Description |
| --- | --- |
| `olist_setup.sql` | Creates the tables and loads the CSV files into MySQL |
| `cleaning_script.sql` | Data quality checks and cleaning |
| `extracting_insights.sql` | My original working file, messy, with all my attempts |
| `final_queries.sql` | Final, corrected answers to the 12 business questions |
| `tableau_tables/` | Query results exported for Tableau |

## The 12 business questions

| # | Team | Question |
| --- | --- | --- |
| 1 | Finance | How do customers pay? Orders, total and average amount per payment method |
| 2 | Sales | Top 10 product categories by revenue and their share of total revenue |
| 3 | Marketing | On which days and hours do we receive the most orders? |
| 4 | Operations | Share of late deliveries per month: are we getting better or worse? |
| 5 | Seller Relations | Top 10 sellers by revenue, with state, orders and number of products |
| 6 | Marketing | Top states by number of customers and average spend per customer |
| 7 | Customer Experience | Do late deliveries hurt review scores? |
| 8 | Product | Lowest-rated categories (with at least 100 reviewed orders) |
| 9 | Logistics | Is shipping to another state more expensive and slower? |
| 10 | CEO | Monthly revenue, number of orders and month-over-month growth |
| 11 | Retention | What % of customers came back, and how long until their 2nd order? |
| 12 | Sales | Top 10 most valuable customers |

## Data cleaning highlights

- Hidden carriage-return characters (`\r`) at the end of text columns broke exports and map recognition in Tableau
- City names with encoding errors, HTML/URL codes, accents and inconsistent spellings
- A review comment with a backslash that merged two rows during import
- `customer_id` is created per order; real customers are identified by `customer_unique_id`

## Key findings

- 📉 Late deliveries rose from under 1% to nearly 19% between early 2017 and spring 2018
- ⭐ Orders delivered 15+ days late get under 2 stars on average, vs ~4.3 for early deliveries
- 🚚 Shipping to another state costs ~76% more and takes almost twice as long
- 🔁 Only ~3.1% of customers placed a second order, after ~80 days on average

## SQL techniques used

Joins (inner, left, self), CTEs, subqueries, `CASE WHEN` and conditional aggregation, date functions (`DATEDIFF`, `DATE_FORMAT`), window functions (`ROW_NUMBER`, `RANK`, `LAG`, `SUM() OVER`), `GROUP BY` / `HAVING`.

## What I learned

The most important lesson: after every join, ask **"what does one row represent now?"** Most of my mistakes came from counting the wrong thing (for example, payment rows instead of orders).

Next focus: window functions.

## How to reproduce

1. Download the CSV files from Kaggle.
2. Run `olist_setup.sql` in MySQL (update the file paths to your own folder first).
3. Run `cleaning_script.sql`.
4. Run the queries in `final_queries.sql`.
