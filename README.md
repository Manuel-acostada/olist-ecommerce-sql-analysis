# Olist E-Commerce — SQL Business Analysis (MySQL)

Personal SQL project analyzing **Olist**, a real Brazilian e-commerce marketplace: ~100k orders from 2016 to 2018 across 8 related tables. I answer six business questions about sales, products, delivery, customers and payments using **MySQL 8**, and turn the results into recommendations.

## Dataset
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (CC BY-NC-SA 4.0), loaded into a MySQL database called `olist`.

| Table | Rows | Description |
|---|---|---|
| `orders` | 99,441 | Order status and purchase / delivery dates |
| `order_items` | 112,650 | Products in each order, price and freight |
| `order_payments` | 103,886 | Payment type, installments and amount |
| `order_reviews` | 99,224 | Customer review score (1–5) |
| `customers` | 99,441 | Customer location (city, state) |
| `products` | 32,951 | Product category and dimensions |
| `sellers` | 3,095 | Seller location |
| `category_translation` | 71 | Category names in English |

## Skills used
`JOIN` across multiple tables · CTEs (`WITH`) · window functions (`LAG`, `SUM() OVER`) · `CASE WHEN` segmentation · aggregations · date functions (`DATEDIFF`, `DATE_FORMAT`)

## Repository structure
```
queries/
├── 01_monthly_sales_trend.sql
├── 02_top_categories.sql
├── 03_delivery_delay_vs_reviews.sql
├── 04_sales_by_state.sql
├── 05_payment_methods.sql
└── 06_repeat_customers.sql
```

---

## 1. How did sales evolve month by month?
📄 [`queries/01_monthly_sales_trend.sql`](queries/01_monthly_sales_trend.sql) — delivered orders, revenue = product price (freight excluded)

```mermaid
xychart-beta
    title "Monthly revenue (BRL thousands), delivered orders"
    x-axis ["17-01","17-02","17-03","17-04","17-05","17-06","17-07","17-08","17-09","17-10","17-11","17-12","18-01","18-02","18-03","18-04","18-05","18-06","18-07","18-08"]
    y-axis "Revenue (k)" 0 --> 1100
    line [112, 234, 359, 341, 489, 422, 482, 555, 607, 648, 988, 726, 925, 826, 953, 974, 978, 856, 868, 839]
```

| Period | Orders / month | Revenue / month | Avg order value |
|---|---|---|---|
| Jan 2017 | 750 | R$ 111,798 | R$ 149.06 |
| Nov 2017 (peak) | 7,289 | R$ 987,765 | R$ 135.51 |
| Jan–Aug 2018 (avg) | ~6,600 | ~R$ 902,000 | ~R$ 137 |

**Insights**
- Revenue grew about **8×** from January 2017 to the 2018 level, then **plateaued** at R$ 840k–980k per month during 2018.
- **November 2017 was the best month** (+52% vs. October), driven by Black Friday. December dropped 26.5%.
- The average order value stayed stable (R$ 124–149), so growth came from **more orders, not bigger orders**.

**Recommendation:** Plan inventory, logistics and marketing around Black Friday, and look for new growth levers (new categories, repeat purchases) since volume stopped growing in 2018.

---

## 2. Which product categories generate the most revenue?
📄 [`queries/02_top_categories.sql`](queries/02_top_categories.sql)

| Category | Units sold | Revenue | Avg price | Share |
|---|---|---|---|---|
| health_beauty | 9,465 | R$ 1,233,132 | R$ 130.28 | 9.33% |
| watches_gifts | 5,859 | R$ 1,166,177 | R$ 199.04 | 8.82% |
| bed_bath_table | 10,953 | R$ 1,023,435 | R$ 93.44 | 7.74% |
| sports_leisure | 8,431 | R$ 954,853 | R$ 113.25 | 7.22% |
| computers_accessories | 7,644 | R$ 888,725 | R$ 116.26 | 6.72% |
| furniture_decor | 8,160 | R$ 711,928 | R$ 87.25 | 5.38% |
| housewares | 6,795 | R$ 615,629 | R$ 90.60 | 4.66% |
| cool_stuff | 3,718 | R$ 610,204 | R$ 164.12 | 4.62% |
| auto | 4,140 | R$ 578,967 | R$ 139.85 | 4.38% |
| toys | 4,030 | R$ 471,286 | R$ 116.94 | 3.56% |

**Insights**
- **Health & beauty** leads revenue (9.3%).
- **Watches & gifts** is #2 in revenue with far fewer units, thanks to the highest average price (R$ 199).
- **Bed, bath & table** sells the most units but at a low price (R$ 93).
- Sales are spread out: the top 10 categories make up about 62% of revenue.

**Recommendation:** Prioritize watches & gifts in campaigns (high value per sale), and use bed/bath/table as a high-volume category for cross-selling.

---

## 3. Do late deliveries hurt customer reviews?
📄 [`queries/03_delivery_delay_vs_reviews.sql`](queries/03_delivery_delay_vs_reviews.sql) — actual vs. estimated delivery date

| Delivery | Reviews | % of orders | Avg score | % negative (1–2 ★) |
|---|---|---|---|---|
| On time or early | 89,944 | 93.3% | **4.29** | 9.3% |
| 1–3 days late | 1,856 | 1.9% | 3.29 | 32.2% |
| 4–7 days late | 1,756 | 1.8% | 2.10 | 67.7% |
| 8+ days late | 2,797 | 2.9% | **1.70** | 79.2% |

```mermaid
xychart-beta
    title "Average review score by delivery delay"
    x-axis ["On time", "1-3 days late", "4-7 days late", "8+ days late"]
    y-axis "Avg score" 0 --> 5
    bar [4.29, 3.29, 2.10, 1.70]
```

**Insights**
- This is the **strongest finding**: every extra day of delay lowers satisfaction. Orders 8+ days late average **1.70 ★**, and **79%** of them get a negative review.
- Late orders are only ~6.6% of the total, but they generate about **one third of all negative reviews**.

**Recommendation:** Treat on-time delivery as a top KPI: set more realistic delivery estimates, monitor sellers and carriers with frequent delays, and proactively contact customers when an order is going to be late.

---

## 4. Which states buy the most, and how is their delivery?
📄 [`queries/04_sales_by_state.sql`](queries/04_sales_by_state.sql)

| State | Orders | Revenue | Avg freight | Avg delivery days |
|---|---|---|---|---|
| SP | 40,501 | R$ 5,067,633 | R$ 17.33 | **8.7** |
| RJ | 12,350 | R$ 1,759,651 | R$ 23.95 | 15.2 |
| MG | 11,354 | R$ 1,552,482 | R$ 23.46 | 11.9 |
| RS | 5,345 | R$ 728,897 | R$ 24.80 | 15.2 |
| PR | 4,923 | R$ 666,064 | R$ 23.49 | 11.9 |
| SC | 3,546 | R$ 507,012 | R$ 24.85 | 14.9 |
| BA | 3,256 | R$ 493,584 | R$ 29.96 | **19.3** |
| DF | 2,080 | R$ 296,498 | R$ 23.86 | 12.9 |
| GO | 1,957 | R$ 282,837 | R$ 26.25 | 15.5 |
| ES | 1,995 | R$ 268,643 | R$ 24.57 | 15.7 |

**Insights**
- **São Paulo (SP)** alone accounts for ~42% of delivered orders, with the cheapest freight and fastest delivery (8.7 days), likely because many sellers are located there.
- Delivery gets slower and more expensive farther from SP: Bahia (BA) takes **19.3 days** with R$ 30 average freight.

**Recommendation:** Recruit sellers or add distribution points outside SP (e.g. RJ, MG, Northeast) to cut delivery times and freight costs, which would also improve reviews (see question 3).

---

## 5. How do customers pay?
📄 [`queries/05_payment_methods.sql`](queries/05_payment_methods.sql)

| Payment type | Orders | Total paid | Share of value | Avg payment | Avg installments |
|---|---|---|---|---|---|
| credit_card | 76,505 | R$ 12,542,084 | 78.3% | R$ 163.32 | 3.5 |
| boleto | 19,784 | R$ 2,869,361 | 17.9% | R$ 145.03 | 1.0 |
| voucher | 3,866 | R$ 379,437 | 2.4% | R$ 65.70 | 1.0 |
| debit_card | 1,528 | R$ 217,990 | 1.4% | R$ 142.57 | 1.0 |

**Insights**
- **Credit card dominates** (78% of value) and customers split payments into **3.5 installments on average**. Paying in installments is a key buying behavior in Brazil.
- **Boleto** (bank slip, paid in cash or online banking) is still relevant at ~18%, which matters for customers without credit cards.

**Recommendation:** Keep interest-free installment offers as a conversion tool, especially on high-price categories, and keep boleto available to avoid losing customers without cards.

---

## 6. How many customers come back?
📄 [`queries/06_repeat_customers.sql`](queries/06_repeat_customers.sql) — customers identified by `customer_unique_id`

| Customer type | Customers | % |
|---|---|---|
| 1 order | 90,557 | 97.00% |
| 2 orders | 2,573 | 2.76% |
| 3+ orders | 228 | 0.24% |

**Insights**
- Only **3%** of customers placed more than one order. Olist depends almost entirely on **new customers**.

**Recommendation:** Build retention: post-purchase emails, coupons for a second purchase and a loyalty program. Fixing late deliveries (question 3) should also help, since a bad first experience lowers the chance of coming back.

---

## Key takeaways
1. **Delivery time drives satisfaction:** late orders drop reviews from 4.29 to as low as 1.70 ★.
2. **Growth stalled in 2018** after a strong 2017, with Black Friday as the biggest sales event.
3. **Sales and logistics are concentrated in São Paulo**; other regions pay more and wait longer.
4. **Customer retention is very low (3%)**, which is the biggest growth opportunity.

## Limitations
- Data covers Jan 2017 – Aug 2018 for the monthly trend (2016 and Sep–Oct 2018 have very few orders).
- Revenue uses item prices only; freight and discounts are excluded.
- The dataset does not include costs or margins, so profitability can't be measured.

## How to reproduce
1. Download the dataset from Kaggle and load the CSV files into a MySQL database called `olist`.
2. Run the files in `queries/` in MySQL Workbench or any MySQL 8 client.

---
**Author:** Manuel Ernesto Acosta Tirado — Mechatronics Engineer & Data Analyst
