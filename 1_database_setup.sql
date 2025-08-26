-- Create database and table structure
CREATE DATABASE retail_sales_db;
USE retail_sales_db;
DROP TABLE IF EXISTS retail_sales;
CREATE TABLE retail_sales (
    Sale_ID VARCHAR(10) PRIMARY KEY,
    Date DATE NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Product_Name VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    Quantity INT NOT NULL,
    Total_Sale DECIMAL(10,2) NOT NULL
);

DESCRIBE retail_sales;
SELECT *
	FROM retail_sales;
SHOW VARIABLES LIKE 'secure_file_priv';
-- Change the file permission in windows directory C:\ProgramData\MySQL\MySQL Server 8.0
-- Make sure that before changing stop the MYSQL80 from services. After chaning the follwing code restart MYSQL80 and Workbench again.
-- #secure-file-priv="C:/ProgramData/MySQL/MySQL Server 8.0/Uploads"
-- secure-file-priv=""
SELECT @@secure_file_priv;
-- Import data from CSV
LOAD DATA INFILE 'F:/retail_sales_data.csv'
INTO TABLE retail_sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;