# Babysitting Data Warehouse

This project demonstrates the design and implementation of a **Data Warehouse** in **MySQL** for babysitting service operations.

---

## Overview
This project was developed as part of a Data Warehouse assignment.  
The **OLTP schema** (Customer, Club, Employee, JobType, Job) was **provided by the instructor**,  
while the **Star Schema (Data Warehouse model)** and ETL process were **independently designed and implemented by myself**.

The objective is to transform transactional data into a warehouse model for analytical purposes.

---

## Project Structure
| File | Description |
|------|--------------|
| create_tables.sql | Creates both OLTP and Data Warehouse tables |
| insert_data.sql | Inserts mock data and performs ETL (extract-transform-load) |
| queries_analysis.sql | Analytical queries for business reporting |
| er_diagram.png | Star Schema ER Diagram |

---
## Source Data (OLTP)
The **OLTP schema** shown below was provided by the instructor as the transactional data source.

![OLTP ER Diagram](oltp_er.png)

It contains the following tables:
- Customer  
- Club  
- Employee  
- JobType  
- Job

---

## Schema Design
The **Star Schema** below was independently designed and implemented by myself.

![ER Diagram](er_diagram.png)

- **Fact Table:** babysitting_fact
  - Measures: amount_paid, hours_worked
- **Dimension Tables:**
  - customer_dim
  - club_dim
  - employee_dim
  - date_dim

---

## How to Run
1. Open **MySQL Workbench**
2. Run create_tables.sql
3. Run insert_data.sql
4. Run queries_analysis.sql to view analytical reports

---

## Example Reports
- Monthly revenue by club  
- Top 5 employees by total revenue  
- Employees with most weekend jobs  
- Q1 2024 revenue by club  
- Club with the most distinct customers  

---

## Tech Stack
- MySQL 8.0
- SQL (ETL & Star Schema Design)
- Data Warehouse Concepts

---
