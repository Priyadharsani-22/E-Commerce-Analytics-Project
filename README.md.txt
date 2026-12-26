# E-Commerce Sales Analytics Dashboard

An end-to-end analytics project covering data generation, SQL modeling, and a three-page Power BI dashboard.

## Business Problem
An online store has sales data across customers, products, orders, and reviews, but no clear view of revenue, product performance, inventory risk, or customer behavior. This project answers those questions.

## Tools
- **Python** (pandas, SQLAlchemy, pyodbc): generates and loads the data
- **SQL Server Express**: stores the data and defines reporting views
- **Power BI**: three interactive dashboard pages with DAX measures

## Project Structure
- `data-scripts/`: Python scripts to generate and load the data
- `sql-queries/`: table schema and reporting views
- `datasets/`: generated CSV files
- `power-bi/`: the Power BI dashboard file
- `documentation/`: screenshots of the dashboard

## Dashboard Pages
1. **Executive Overview**: completed revenue, monthly trend, category revenue, and key takeaways
2. **Products and Inventory**: product profitability, stock alerts, and gross profit by category
3. **Customers and Operations**: top customers, country revenue, order status, and monthly completion rate

## How to Run
1. Run `data-scripts/generate_sample_data.py` to create the CSV files.
2. Run `sql-queries/schema.sql` and `sql-queries/views.sql` in SQL Server.
3. Run `data-scripts/load_to_sql.py` to load the data.
4. Open `power-bi/E-Commerce-Dashboard.pbix` and refresh.

## Note on Data
All data is synthetic and generated for this project. The patterns are not real business results.

## Author
Priyadharsani B