
/* ==============================
   1) CREATE TABLES (OLTP + DW)
   ============================== */

-- Create and select database
CREATE DATABASE IF NOT EXISTS babysitting_dw;
USE babysitting_dw;

-- Drop DW first (to avoid FK issues), then OLTP
DROP TABLE IF EXISTS babysitting_fact;
DROP TABLE IF EXISTS date_dim;
DROP TABLE IF EXISTS employee_dim;
DROP TABLE IF EXISTS club_dim;
DROP TABLE IF EXISTS customer_dim;

DROP TABLE IF EXISTS Job;
DROP TABLE IF EXISTS JobType;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS Club;
DROP TABLE IF EXISTS Customer;

-- ---------- OLTP (Source) ----------
CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(255),
    Address VARCHAR(255),
    Phone VARCHAR(50),
    RegDate DATE
);

CREATE TABLE Club (
    ClubID INT PRIMARY KEY,
    ClubName VARCHAR(255),
    Address VARCHAR(255),
    Phone VARCHAR(50),
    Region VARCHAR(100),
    ManagerName VARCHAR(255)
);

CREATE TABLE Employee (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(255),
    Position VARCHAR(100),
    HireDate DATE,
    ClubID INT,
    Phone VARCHAR(50)
);

CREATE TABLE JobType (
    JobTypeID INT PRIMARY KEY,
    TypeName VARCHAR(100),
    BaseRate DECIMAL(10,2)
);

CREATE TABLE Job (
    JobNumber INT PRIMARY KEY,
    CustomerID INT,
    EmployeeID INT,
    ClubID INT,
    JobTypeID INT,
    `Date` DATE,
    TimeBegin TIME,
    TimeEnd TIME,
    Amount DECIMAL(10,2),
    `Status` VARCHAR(50)
);

-- ---------- Data Warehouse (Dims/Facts) ----------
CREATE TABLE customer_dim (
    customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    customer_name VARCHAR(255),
    customer_address VARCHAR(255),
    customer_phone VARCHAR(50),
    registration_date DATE,
    effective_date DATE,
    expiry_date DATE,
    current_flag CHAR(1)
);

CREATE TABLE club_dim (
    club_key INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT,
    club_name VARCHAR(255),
    club_location VARCHAR(255),
    club_manager VARCHAR(255)
);

CREATE TABLE employee_dim (
    employee_key INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    employee_name VARCHAR(255),
    club_id INT,
    employee_phone VARCHAR(50),
    hire_date DATE,
    hourly_rate DECIMAL(10,2)
);

CREATE TABLE date_dim (
    date_key INT PRIMARY KEY,
    full_date DATE,
    day_of_week TINYINT,
    day_name VARCHAR(20),
    day_of_month TINYINT,
    month TINYINT,
    month_name VARCHAR(20),
    quarter TINYINT,
    year INT,
    is_weekend CHAR(1)
);

CREATE TABLE babysitting_fact (
    fact_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_key INT,
    employee_key INT,
    club_key INT,
    date_key INT,
    amount_paid DECIMAL(10,2),
    hours_worked DECIMAL(5,2),
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_key) REFERENCES customer_dim(customer_key),
    CONSTRAINT fk_fact_employee FOREIGN KEY (employee_key) REFERENCES employee_dim(employee_key),
    CONSTRAINT fk_fact_club     FOREIGN KEY (club_key)     REFERENCES club_dim(club_key),
    CONSTRAINT fk_fact_date     FOREIGN KEY (date_key)     REFERENCES date_dim(date_key)
);
