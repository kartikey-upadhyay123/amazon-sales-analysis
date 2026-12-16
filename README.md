# Amazon E-commerce Sales Analysis (SQL Server + Excel)

Analysis of 100,000 e-commerce orders (January 2020 to December 2024) using **Microsoft SQL Server** for the analysis and **Microsoft Excel** (pivot tables) for the dashboard.

---

## Business questions

| Area | Question |
|---|---|
| KPIs | What are total revenue, orders, quantity, AOV, cancellation rate and shipping cost %? |
| Trends | How does revenue move month by month, and what is the month-over-month growth? |
| Trends | How does monthly revenue split by category? |
| Orders | How many orders are delivered vs cancelled? |
| Products | Which 10 products earn the most, and which country leads for each? |
| Products | How do discount levels affect revenue, orders and AOV? |
| Geography | How much does each country contribute? Which cities are top 3 and bottom 3? |
| Customers | Who are the repeat customers and the top 10 customers by revenue? |
| Sellers / Payments | Who are the top 5 sellers? Which payment methods are used most? |

All queries are in [`sql/amazon_sales_analysis.sql`](sql/amazon_sales_analysis.sql).

---

## KPIs

| KPI | Value |
|---|---|
| Total Revenue | 91,825,647.92 |
| Total Orders | 100,000 |
| Total Quantity Sold | 300,140 |
| Average Order Value | 918.26 |
| Cancellation Rate | 3.03% |
| Shipping Cost % of Revenue | 0.81% |

---

## Key insights

1. **The United States brings 70% of revenue.** India is second with 15.1%, then Canada (5.8%), UK (4.9%) and Australia (4.1%).
2. **Credit card is the main payment method** with 35% of orders. Debit card is 20%, UPI and Amazon Pay about 15% each. Cash on Delivery is only 4.9%.
3. **Bigger discounts give smaller orders.** AOV drops step by step from 987.91 at 0% discount to 726.65 at 30% discount. Orders with no discount are 40% of all orders and 43% of revenue.
4. **Order status:** 74.6% delivered, 15.2% shipped, 4.1% pending, 3.05% returned and 3.03% cancelled.
5. **Revenue is flat year to year**, about 18.2M to 18.5M each year from 2020 to 2024, with no clear growth trend.
6. **Products and categories are very evenly matched.** The top 10 products all fall between 1.88M and 1.94M revenue, and the six categories are each about 15.2M to 15.6M.
7. **Top cities by revenue:** Charlotte, Dallas and San Jose.

---

## Data quality findings

- **Customer IDs are not unique to one name.** 29,643 of 43,233 CustomerIDs have more than one CustomerName. CustomerID was used as the customer key.
- **City and country do not always match.** For example, "Los Angeles" and "Phoenix" also appear with Country = Australia. Because of this, the bottom-cities query groups by City + Country.
- The near-equal revenue across products, categories and years suggests this is a **generated (synthetic) practice dataset**. The SQL methods carry over to real data, but the business conclusions above describe this dataset only.

---

## SQL concepts used

`GROUP BY` / `HAVING` · aggregate functions · `CASE` · date functions (`YEAR`, `MONTH`, `DATENAME`) · CTEs · `JOIN` · window functions (`ROW_NUMBER`, `RANK`, `LAG`, `SUM() OVER()`) · percentage-of-total calculations

---

## Dashboard (Excel)

KPI cards · revenue by country · payment method split · top sellers · top and bottom cities · delivered vs cancelled orders.

File: [`dashboard/Amazon_Sales_Dashboard.xlsx`](dashboard/Amazon_Sales_Dashboard.xlsx). The pivot tables are saved as values so the file stays small; the full data is in `data/`.

---

## Dataset

- 100,000 rows, 21 columns: OrderID, OrderDate, CustomerID, CustomerName, ProductID, ProductName, Category, Brand, Quantity, UnitPrice, Discount, Tax, ShippingCost, TotalAmount, PaymentMethod, OrderStatus, City, State, Country, SellerID (plus Year_Month).
- No missing values.
- Public practice dataset, included in full in `data/` as two zipped CSV parts (2020–2022 and 2023–2024). Unzip both and combine them to get all 100,000 rows.

---

## Project structure

```
amazon-sales-analysis/
├── data/ecommerce_sales_part1.zip, ecommerce_sales_part2.zip
├── sql/amazon_sales_analysis.sql
├── dashboard/Amazon_Sales_Dashboard.xlsx
└── README.md
```

---

## Next steps

- Year-over-year growth analysis
- RFM customer segmentation
- Same analysis in Python (pandas) and Power BI

---

**Kartikey Upadhyay** · [Portfolio](https://kartikey-upadhyay123.github.io) · [LinkedIn](https://www.linkedin.com/in/kartikey-upadhyay-4a2974374/) · [GitHub](https://github.com/kartikey-upadhyay123)
