# Inventory and Supply Chain Analytics (SQL + Power BI)

A demand vs. availability analysis for a 20-product electronics catalogue. Raw data is loaded into SQL Server, validated, cleaned in a separate production database, and reported in Power BI with DAX measures.

> **Course context:** this project was built while following a Power BI course (Insigh BI layout). The SQL validation checks, the test-to-production cleaning step and the written documentation are described below. <!-- Edit this line to say exactly what you added yourself. -->

## Business question
Where does product availability fall short of demand, and what is the estimated value of that unmet demand?

## Data
| File | Description |
|---|---|
| `data/inventory_demand_dataset.csv` | 99 rows: order date, product ID, availability, demand (Jan 2024 - Dec 2026) |
| `data/products.csv` | 20 products with product name and unit price (USD) |

Limitations: the dataset is small (99 rows across 93 distinct dates) and appears to be sample/synthetic data. Findings illustrate the method, not a real business.

## Workflow
1. **Load and join** (`sql/01_inventory_data_join.sql`): LEFT JOIN demand records to products to bring in product name and unit price, saved as `new_table` in a `test_env` database.
2. **Validate** (`sql/02_data_quality_and_validation.sql`): row count and date range, NULL checks per column, duplicate date + product rows, impossible values (negative demand/availability, zero or negative price), whitespace in product names, one name per product ID, and a SQL recomputation of the report totals.
3. **Clean to production**: a `production_env` database holds `demand_availability_clean`, with correct data types (DATE, INT) and trimmed product names.
4. **Report** (`power-bi/`): Power BI report with the DAX measures listed below.

## DAX measures
`Total Demand`, `Total Availability`, `Total Supply Shortage` (demand minus availability), `Total Number of Days`, `Average Demand Per Day`, `Average Availability Per Day`, `Total Loss`, `Total Profit`, `Average Loss Per Day`. Definitions are in `power-bi/dax_measures_reference.xlsx`.

**Metric definitions:** `Total Loss` is the unit-price value of the shortfall on days where demand exceeded availability. `Total Profit` is the unit-price value of the surplus on days where availability exceeded demand. Surplus stock is not realised profit, so treat it as excess availability value.

## Results computed from the CSV files in this repo
Calculated directly from `data/` (the same logic as check G and F in the SQL file):

| Metric | Value |
|---|---|
| Rows / distinct dates | 99 / 93 |
| Total demand | 3,724 units |
| Total availability | 3,145 units |
| Supply shortage | 579 units |
| Rows where demand > availability | 81 of 99 |
| Rows where availability > demand | 18 of 99 |
| Value of shortfall (unit price x shortage) | $97,367.04 |
| Value of surplus (unit price x surplus) | $21,526.33 |

Products with the largest shortfall value: 4K Smart TV ($19,499.61), Digital Camera ($17,999.40), VR Headset ($12,399.69), Action Camera ($11,049.35), Smart Thermostat ($7,149.45).

<!-- Dashboard KPI values: add them here only after they match the SQL/CSV results above. -->

## Repository structure
```
data/            source CSV files
sql/             join, data-quality checks, test-to-production cleaning
power-bi/        .pbix report + DAX reference
documentation/   report PDF
```

## How to run
1. In SQL Server, create `test_env` and import the two CSV files as `Test+Environment+Inventory+Dataset` and `Products`.
2. Run `sql/01_inventory_data_join.sql`, then `sql/02_data_quality_and_validation.sql`.
3. Open the `.pbix` in Power BI Desktop and point the data source to your own server.

## Limitations and next steps
- Small sample; not suitable for forecasting.
- SQL scripts use SQL Server syntax (`TRY`, `GETDATE`, `..` database references).
- Next: add a product-level shortage ranking visual and a monthly trend.

## Author
Paras Shinkar
