# E-Commerce Sales, Customer Behaviour & Business Intelligence Analytics

**A MySQL-only portfolio project | SQL | MySQL 8.0+**

## Overview
This project models a small e-commerce business and uses SQL to analyse sales, customer purchasing activity, product performance, order status and revenue trends.

It develops the supplied *E-Commerce Sales & Customer Analytics* mini-project into a more complete SQL portfolio project while retaining its four-table design and sample business scenario.

## Technology
- MySQL 8.0+
- MySQL Workbench (optional client for running the script)

No Python, Pandas, Excel, Power BI or other analytics technologies are used.

## Database schema
- `Customers` — customer profile, city, region and customer segment
- `Products` — product name, category and listed price
- `Orders` — customer order date and order status
- `OrderDetails` — products, quantities and unit prices for each order

Relationships:
- One customer can place many orders.
- One order can contain many order-detail rows.
- One product can appear in many order-detail rows.

## SQL skills demonstrated
- Database and table creation
- Primary keys and foreign keys
- INNER JOIN and LEFT JOIN
- GROUP BY and HAVING
- Aggregate functions: SUM, AVG, COUNT
- CASE expressions for rule-based customer categorisation
- Subqueries and Common Table Expressions (CTEs)
- Window functions: RANK, DENSE_RANK, LAG and cumulative SUM
- Date-based grouping and month-over-month comparison
- NULL handling with COALESCE and NULLIF
- Data validation queries

## Business questions explored
1. What are total sales across all order statuses?
2. What is delivered revenue and average delivered order value?
3. Which products sell the most units?
4. Which customers generate the highest delivered revenue?
5. Which categories and regions contribute the most revenue?
6. How does revenue change month by month?
7. Which products rank highest within each category?
8. Which customers are repeat purchasers?
9. Which customers have no delivered purchases?
10. What percentage of delivered revenue does each product contribute?

## How to run
1. Install or open MySQL 8.0+ and launch MySQL Workbench.
2. Open `ecommerce_sales_customer_analytics.sql`.
3. Review the script. It creates/rebuilds a database named `ecommerce_db`.
4. If you already have a database with that name, back it up first: the script drops and recreates the four project tables.
5. Execute the script and inspect the result grids for each query.

## Dataset and limitations
The project uses the compact sample dataset from the original supplied PDF: five customers, five products, six orders and eight order-detail rows. One sample customer name has been anonymised for public portfolio use.

This dataset is suitable for demonstrating SQL syntax and analytical query design, but it is too small to support broad business conclusions. The source data contains selling prices but no cost data, so profit and profit margin are not calculated. Sales queries that explicitly say *Delivered* exclude pending orders; the all-status total is labelled separately.

## Repository contents
- `ecommerce_sales_customer_analytics.sql` — complete database setup, sample data, validation checks and 23 analytical query sections.
- `README.md` — project description, schema, skills, run instructions and limitations.
- `portfolio_descriptions.txt` — suggested CV, LinkedIn and GitHub descriptions.

## Portfolio note
Describe this accurately as a self-directed SQL analytics project. Do not claim production deployment, real-company data, measured business impact or profit analysis.
