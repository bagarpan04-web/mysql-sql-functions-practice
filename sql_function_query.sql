
DROP DATABASE IF EXISTS module5_functions_lab;
CREATE DATABASE module5_functions_lab;
USE module5_functions_lab;

-- Table 1: Raw Customer Leads (contains messy whitespace, mixed cases, nulls)
CREATE TABLE raw_customers (
    customer_id INT PRIMARY KEY,
    raw_name VARCHAR(100),
    raw_email VARCHAR(100),
    raw_phone VARCHAR(30),
    city VARCHAR(50),
    signup_date DATE,
    loyalty_points INT,
    referral_code VARCHAR(20)
);

INSERT INTO raw_customers VALUES
(101, '   arjun   sharma  ', 'ARJUN.SHARMA@GMAIL.COM  ', '+91-98765-43210', 'mumbai', '2025-01-15', 450, 'REF-2025-A'),
(102, 'Priya   Verma', '  priya.v@yahoo.co.in', '98111 22233', 'DELHI', '2025-03-22', NULL, NULL),
(103, '  ROHAN   KAPOOR ', 'rohan.kapoor@outlook.com', '(022) 2456-7890', '  Bangalore ', '2024-11-05', 1200, 'REF-2024-X'),
(104, 'sneha nair', NULL, '98450-11223', 'kochi', '2026-01-10', 80, NULL),
(105, '  Vikram   Singh ', 'vikram.s@company.org', '+91 99000 88776', 'Pune', '2025-08-30', NULL, 'REF-2025-B'),
(106, 'Ananya Das   ', 'ANANYA.DAS@GMAIL.COM', '98300-55443', 'kolkata', '2026-02-14', 310, NULL),
(107, '  kabir   mehta', 'kabir.m@hotmail.com', NULL, 'Ahmedabad', '2024-06-18', 2500, 'REF-2024-Z'),
(108, 'Meera Joshi', 'meera.joshi@gmail.com  ', '98200 77665', 'MUMBAI', '2026-03-01', 0, 'REF-2026-C');

-- Table 2: Sales Transactions (contains decimals, discounts, taxes, dates)
CREATE TABLE sales_orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id INT,
    product_sku VARCHAR(30),
    unit_price DECIMAL(10, 4),
    quantity INT,
    discount_pct DECIMAL(5, 2),
    tax_rate DECIMAL(5, 4),
    order_date DATE,
    delivery_date DATE,
    FOREIGN KEY (customer_id) REFERENCES raw_customers(customer_id)
);

INSERT INTO sales_orders VALUES
('ORD-2025-001', 101, 'ELEC-LAP-001', 54999.7560, 1, 10.00, 0.1800, '2025-02-01', '2025-02-05'),
('ORD-2025-002', 102, 'HOME-COF-014', 3499.4990, 2, NULL, 0.1200, '2025-04-10', '2025-04-18'),
('ORD-2025-003', 103, 'ELEC-MON-009', 18250.3333, 2, 15.50, 0.1800, '2025-05-12', '2025-05-14'),
('ORD-2025-004', 104, 'BOOK-SQL-101', 649.9900, 3, 5.00, 0.0500, '2026-01-15', '2026-01-22'),
('ORD-2025-005', 105, 'FASH-JKT-042', 4299.8500, 1, NULL, 0.1200, '2025-09-05', '2025-09-12'),
('ORD-2025-006', 106, 'ELEC-MOU-003', 1299.4550, 4, 12.25, 0.1800, '2026-02-20', '2026-02-23'),
('ORD-2025-007', 107, 'HOME-BLN-021', 2899.6000, 1, 20.00, 0.1200, '2025-07-01', NULL),
('ORD-2025-008', 101, 'ELEC-KEY-007', 2450.1250, 2, 0.00, 0.1800, '2026-03-05', '2026-03-08');




-- Query 1: Remove leading and trailing spaces using TRIM()
SELECT 
    customer_id,
    raw_name AS before_trim,
    TRIM(raw_name) AS after_trim,
    TRIM(city) AS clean_city
FROM raw_customers;

-- Query 2: Standardize text casing with UPPER() and LOWER()
SELECT 
    customer_id,
    LOWER(TRIM(raw_email)) AS standardized_email,
    UPPER(TRIM(city)) AS city_uppercase
FROM raw_customers;

-- Query 3: Combine strings cleanly using CONCAT() and CONCAT_WS()
SELECT 
    customer_id,
    CONCAT(TRIM(raw_name), ' (', UPPER(TRIM(city)), ')') AS customer_badge,
    CONCAT_WS(' | ', TRIM(raw_name), LOWER(TRIM(raw_email)), TRIM(city)) AS contact_summary
FROM raw_customers;

-- Query 4: Extract structured codes using SUBSTRING()
-- Breakdown of product_sku (e.g., 'ELEC-LAP-001'): Category (1-4), Subcategory (6-8), Item # (10-12)
SELECT 
    order_id,
    product_sku,
    SUBSTRING(product_sku, 1, 4) AS category_code,
    SUBSTRING(product_sku, 6, 3) AS sub_category,
    SUBSTRING(product_sku, 10, 3) AS item_number
FROM sales_orders;

-- Query 5: Clean phone numbers by chaining REPLACE()
SELECT 
    customer_id,
    raw_phone,
    REPLACE(REPLACE(REPLACE(REPLACE(raw_phone, '-', ''), ' ', ''), '(', ''), ')', '') AS digits_only_phone
FROM raw_customers;

-- Query 6: Extract email username and domain dynamically using SUBSTRING() + INSTR()
SELECT 
    customer_id,
    LOWER(TRIM(raw_email)) AS email,
    SUBSTRING(LOWER(TRIM(raw_email)), 1, INSTR(LOWER(TRIM(raw_email)), '@') - 1) AS email_username,
    SUBSTRING(LOWER(TRIM(raw_email)), INSTR(LOWER(TRIM(raw_email)), '@') + 1) AS email_domain
FROM raw_customers
WHERE raw_email IS NOT NULL;

-- Query 7: Format Proper Case (Title Case) for city names using UPPER, LOWER, LEFT, SUBSTRING
SELECT 
    customer_id,
    city AS raw_city,
    CONCAT(
        UPPER(LEFT(TRIM(city), 1)),
        LOWER(SUBSTRING(TRIM(city), 2))
    ) AS proper_case_city
FROM raw_customers;

-- Query 8: Mask sensitive phone numbers for privacy (show only last 4 digits)
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    CONCAT('XXXXXX', RIGHT(REPLACE(REPLACE(raw_phone, '-', ''), ' ', ''), 4)) AS masked_phone
FROM raw_customers
WHERE raw_phone IS NOT NULL;



-- Query 9: Round prices to 2 decimal places, nearest integer, and nearest hundred using ROUND()
SELECT 
    order_id,
    unit_price AS exact_price,
    ROUND(unit_price, 2) AS rounded_2_dec,
    ROUND(unit_price, 0) AS nearest_rupee,
    ROUND(unit_price, -2) AS nearest_hundred
FROM sales_orders;

-- Query 10: Compare ROUND(), CEIL(), and FLOOR() on gross line totals
SELECT 
    order_id,
    unit_price * quantity AS exact_subtotal,
    ROUND(unit_price * quantity, 2) AS standard_round,
    CEIL(unit_price * quantity) AS rounded_up_ceil,
    FLOOR(unit_price * quantity) AS rounded_down_floor
FROM sales_orders;

-- Query 11: Calculate final payable amount after discount and tax using ROUND()
SELECT 
    order_id,
    ROUND(unit_price * quantity, 2) AS gross_amount,
    ROUND((unit_price * quantity) * (1 - COALESCE(discount_pct, 0) / 100), 2) AS discounted_amount,
    ROUND((unit_price * quantity) * (1 - COALESCE(discount_pct, 0) / 100) * (1 + tax_rate), 2) AS final_invoice_total
FROM sales_orders;

-- Query 12: Use ABS() to measure variance from a target order value of 10,000
SELECT 
    order_id,
    ROUND(unit_price * quantity, 2) AS subtotal,
    ROUND(ABS((unit_price * quantity) - 10000), 2) AS distance_from_10k_target
FROM sales_orders;

-- Query 13: Use MOD() to split customers into A/B test cohorts (Even vs Odd IDs)
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    CASE 
        WHEN MOD(customer_id, 2) = 0 THEN 'Group A (Even ID)'
        ELSE 'Group B (Odd ID)'
    END AS ab_test_cohort
FROM raw_customers;



-- Query 14: Extract YEAR, MONTH, DAY, and weekday name from signup_date
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    signup_date,
    YEAR(signup_date) AS signup_year,
    MONTH(signup_date) AS signup_month,
    DAY(signup_date) AS signup_day,
    DAYNAME(signup_date) AS signup_weekday
FROM raw_customers;

-- Query 15: Calculate customer tenure in days and approximate years using DATEDIFF() & CURDATE()
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    signup_date,
    CURDATE() AS report_date,
    DATEDIFF(CURDATE(), signup_date) AS tenure_days,
    ROUND(DATEDIFF(CURDATE(), signup_date) / 365.25, 1) AS tenure_years
FROM raw_customers;

-- Query 16: Calculate order shipping duration in days using DATEDIFF()
SELECT 
    order_id,
    order_date,
    delivery_date,
    DATEDIFF(delivery_date, order_date) AS shipping_days
FROM sales_orders
WHERE delivery_date IS NOT NULL;

-- Query 17: Format dates for executive reports using DATE_FORMAT()
SELECT 
    order_id,
    order_date,
    DATE_FORMAT(order_date, '%d-%b-%Y') AS readable_date,
    DATE_FORMAT(order_date, '%W, %M %D, %Y') AS full_formal_date,
    DATE_FORMAT(order_date, '%Y-Q%q') AS fiscal_quarter
FROM sales_orders;

-- Query 18: Add estimated warranty/return windows using DATE_ADD()
SELECT 
    order_id,
    product_sku,
    order_date,
    DATE_ADD(order_date, INTERVAL 14 DAY) AS return_deadline,
    DATE_ADD(order_date, INTERVAL 1 YEAR) AS warranty_expiry
FROM sales_orders;




-- Query 19: Replace missing loyalty points with 0 using IFNULL()
-- Note: In PostgreSQL or ANSI SQL, use COALESCE(loyalty_points, 0)
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    loyalty_points AS raw_points,
    IFNULL(loyalty_points, 0) AS clean_points
FROM raw_customers;

-- Query 20: Provide fallback contact information using COALESCE()
-- Priority: Email -> Phone -> 'No Contact Available'
SELECT 
    customer_id,
    TRIM(raw_name) AS customer_name,
    COALESCE(LOWER(TRIM(raw_email)), TRIM(raw_phone), 'No Contact Available') AS primary_contact
FROM raw_customers;

-- Query 21: Handle NULL discounts safely in arithmetic calculations
-- Without COALESCE/IFNULL, (price * discount_pct) becomes NULL!
SELECT 
    order_id,
    unit_price,
    discount_pct AS raw_discount,
    IFNULL(discount_pct, 0.00) AS applied_discount_pct,
    ROUND(unit_price * (1 - IFNULL(discount_pct, 0) / 100), 2) AS net_unit_price
FROM sales_orders;

-- Query 22: Label missing referral codes and pending deliveries cleanly
SELECT 
    order_id,
    order_date,
    COALESCE(DATE_FORMAT(delivery_date, '%Y-%m-%d'), 'In Transit / Pending') AS delivery_status
FROM sales_orders;




-- Query 23: Complete Customer Dimension Cleaning Pipeline
SELECT 
    customer_id,
    -- Fix double internal spaces and trim outer spaces
    TRIM(REPLACE(REPLACE(raw_name, '   ', ' '), '  ', ' ')) AS full_name,
    COALESCE(LOWER(TRIM(raw_email)), 'missing@placeholder.com') AS email_address,
    CONCAT(UPPER(LEFT(TRIM(city), 1)), LOWER(SUBSTRING(TRIM(city), 2))) AS city,
    COALESCE(referral_code, 'ORGANIC') AS acquisition_channel,
    IFNULL(loyalty_points, 0) AS loyalty_points,
    DATE_FORMAT(signup_date, '%b %Y') AS cohort_month
FROM raw_customers
ORDER BY customer_id;

-- Query 24: Financial Invoice Summary Report (Joined + Transformed)
SELECT 
    o.order_id,
    UPPER(TRIM(c.raw_name)) AS customer_name,
    SUBSTRING(o.product_sku, 1, 4) AS department,
    DATE_FORMAT(o.order_date, '%d %b %Y') AS order_date,
    ROUND(o.unit_price * o.quantity, 2) AS subtotal,
    ROUND((o.unit_price * o.quantity) * (IFNULL(o.discount_pct, 0) / 100), 2) AS discount_saved,
    ROUND((o.unit_price * o.quantity) * (1 - IFNULL(o.discount_pct, 0) / 100) * (1 + o.tax_rate), 2) AS grand_total,
    COALESCE(CAST(DATEDIFF(o.delivery_date, o.order_date) AS CHAR), 'Pending') AS days_to_deliver
FROM sales_orders o
JOIN raw_customers c ON o.customer_id = c.customer_id
ORDER BY grand_total DESC;

-- Query 25: Cohort & Category Aggregation Using Transformed Fields
SELECT 
    SUBSTRING(product_sku, 1, 4) AS category_code,
    YEAR(order_date) AS order_year,
    COUNT(order_id) AS total_orders,
    ROUND(SUM((unit_price * quantity) * (1 - IFNULL(discount_pct, 0) / 100)), 2) AS net_revenue,
    ROUND(AVG(unit_price), 2) AS avg_unit_price
FROM sales_orders
GROUP BY SUBSTRING(product_sku, 1, 4), YEAR(order_date)
ORDER BY order_year DESC, net_revenue DESC;
