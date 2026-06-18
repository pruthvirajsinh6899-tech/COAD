-- Restaurant Ordering System Database
-- SQLite script for SQLiteOnline
-- Includes schema, sample data, views, analytics queries, and query performance indexes.

PRAGMA foreign_keys = ON;

-- =====================================================
-- 1. Drop existing objects
-- =====================================================
DROP VIEW IF EXISTS CustomerSalesSummary;
DROP VIEW IF EXISTS DailySalesTrend;

DROP INDEX IF EXISTS idx_orders_customer_id;
DROP INDEX IF EXISTS idx_orderitems_order_id;
DROP INDEX IF EXISTS idx_orderitems_item_id;
DROP INDEX IF EXISTS idx_payments_order_id;

DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS OrderItems;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS MenuItems;
DROP TABLE IF EXISTS MenuCategories;
DROP TABLE IF EXISTS RestaurantTables;
DROP TABLE IF EXISTS Staff;
DROP TABLE IF EXISTS Customers;

-- =====================================================
-- 2. Create tables
-- =====================================================
CREATE TABLE Customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name TEXT NOT NULL,
    phone TEXT,
    email TEXT
);

CREATE TABLE Staff (
    staff_id INTEGER PRIMARY KEY,
    staff_name TEXT NOT NULL,
    role TEXT NOT NULL,
    phone TEXT
);

CREATE TABLE RestaurantTables (
    table_id INTEGER PRIMARY KEY,
    table_number INTEGER NOT NULL,
    capacity INTEGER NOT NULL,
    location TEXT
);

CREATE TABLE MenuCategories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL,
    description TEXT
);

CREATE TABLE MenuItems (
    item_id INTEGER PRIMARY KEY,
    category_id INTEGER NOT NULL,
    item_name TEXT NOT NULL,
    price REAL NOT NULL,
    availability TEXT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES MenuCategories(category_id)
);

CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    staff_id INTEGER NOT NULL,
    table_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    order_status TEXT NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id),
    FOREIGN KEY (table_id) REFERENCES RestaurantTables(table_id)
);

CREATE TABLE OrderItems (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    item_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (item_id) REFERENCES MenuItems(item_id)
);

CREATE TABLE Payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    payment_method TEXT NOT NULL,
    amount REAL NOT NULL,
    payment_date TEXT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- =====================================================
-- 3. Insert sample data
-- =====================================================
INSERT INTO Customers (customer_id, customer_name, phone, email) VALUES
(1, 'Ali Khan', '03001234567', 'ali.khan@email.com'),
(2, 'Sara Ahmed', '03019876543', 'sara.ahmed@email.com'),
(3, 'John Smith', '07123456789', 'john.smith@email.com'),
(4, 'Ayesha Malik', '03005551234', 'ayesha.malik@email.com');

INSERT INTO Staff (staff_id, staff_name, role, phone) VALUES
(1, 'Ahmed Raza', 'Waiter', '03111112222'),
(2, 'Fatima Noor', 'Cashier', '03112223333'),
(3, 'Bilal Hussain', 'Waiter', '03113334444');

INSERT INTO RestaurantTables (table_id, table_number, capacity, location) VALUES
(1, 1, 2, 'Window Area'),
(2, 2, 4, 'Main Hall'),
(3, 3, 6, 'Family Area'),
(4, 4, 2, 'Outdoor Area');

INSERT INTO MenuCategories (category_id, category_name, description) VALUES
(1, 'Starters', 'Light dishes served before main meals'),
(2, 'Main Course', 'Full meal dishes'),
(3, 'Drinks', 'Cold and hot beverages'),
(4, 'Desserts', 'Sweet dishes served after meals');

INSERT INTO MenuItems (item_id, category_id, item_name, price, availability) VALUES
(1, 1, 'Chicken Soup', 5.50, 'Available'),
(2, 2, 'Beef Burger', 9.99, 'Available'),
(3, 2, 'Chicken Biryani', 8.50, 'Available'),
(4, 3, 'Fresh Lime', 3.00, 'Available'),
(5, 4, 'Chocolate Cake', 4.75, 'Available');

INSERT INTO Orders (order_id, customer_id, staff_id, table_id, order_date, order_status) VALUES
(1, 1, 1, 1, '2026-06-01', 'Completed'),
(2, 2, 1, 2, '2026-06-01', 'Completed'),
(3, 3, 3, 3, '2026-06-02', 'Completed'),
(4, 4, 3, 4, '2026-06-03', 'Completed'),
(5, 1, 1, 2, '2026-06-03', 'Completed');

INSERT INTO OrderItems (order_item_id, order_id, item_id, quantity, unit_price) VALUES
(1, 1, 1, 2, 5.50),
(2, 1, 4, 2, 3.00),
(3, 2, 2, 1, 9.99),
(4, 2, 5, 2, 4.75),
(5, 3, 3, 2, 8.50),
(6, 3, 4, 3, 3.00),
(7, 4, 2, 2, 9.99),
(8, 5, 3, 1, 8.50),
(9, 5, 5, 1, 4.75);

INSERT INTO Payments (payment_id, order_id, payment_method, amount, payment_date) VALUES
(1, 1, 'Card', 17.00, '2026-06-01'),
(2, 2, 'Cash', 19.49, '2026-06-01'),
(3, 3, 'Card', 26.00, '2026-06-02'),
(4, 4, 'Cash', 19.98, '2026-06-03'),
(5, 5, 'Card', 13.25, '2026-06-03');

-- =====================================================
-- 4. Create views
-- =====================================================
CREATE VIEW CustomerSalesSummary AS
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(p.amount), 2) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Payments p ON o.order_id = p.order_id
GROUP BY c.customer_id, c.customer_name;

CREATE VIEW DailySalesTrend AS
SELECT 
    o.order_date,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(p.amount), 2) AS total_sales
FROM Orders o
JOIN Payments p ON o.order_id = p.order_id
GROUP BY o.order_date
ORDER BY o.order_date;

-- =====================================================
-- 5. Query performance indexes
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_orders_customer_id 
ON Orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_orderitems_order_id 
ON OrderItems(order_id);

CREATE INDEX IF NOT EXISTS idx_orderitems_item_id 
ON OrderItems(item_id);

CREATE INDEX IF NOT EXISTS idx_payments_order_id 
ON Payments(order_id);

-- =====================================================
-- 6. Table checks
-- =====================================================
SELECT * FROM Customers;
SELECT * FROM MenuItems;
SELECT * FROM Orders;
SELECT * FROM OrderItems;

-- =====================================================
-- 7. View checks
-- =====================================================
SELECT * FROM CustomerSalesSummary;
SELECT * FROM DailySalesTrend;

-- =====================================================
-- 8. Required SQL analytics queries
-- =====================================================

-- Query 1: JOIN + GROUP BY
-- Question: Which menu items are ordered the most?
SELECT 
    mi.item_name,
    SUM(oi.quantity) AS total_quantity_ordered,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM OrderItems oi
JOIN MenuItems mi ON oi.item_id = mi.item_id
GROUP BY mi.item_name
ORDER BY total_quantity_ordered DESC;

-- Query 2: CASE statement
-- Question: How can customers be classified based on spending level?
SELECT 
    c.customer_name,
    ROUND(SUM(p.amount), 2) AS total_spent,
    CASE 
        WHEN SUM(p.amount) >= 25 THEN 'High Spender'
        WHEN SUM(p.amount) >= 15 THEN 'Medium Spender'
        ELSE 'Low Spender'
    END AS customer_category
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Payments p ON o.order_id = p.order_id
GROUP BY c.customer_name
ORDER BY total_spent DESC;

-- Query 3: Window function
-- Question: How can menu items be ranked by sales revenue?
SELECT 
    item_name,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM (
    SELECT 
        mi.item_name,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
    FROM OrderItems oi
    JOIN MenuItems mi ON oi.item_id = mi.item_id
    GROUP BY mi.item_name
) AS item_sales;

-- =====================================================
-- 9. Performance query after indexes
-- =====================================================
SELECT 
    c.customer_name,
    o.order_id,
    mi.item_name,
    oi.quantity,
    oi.unit_price,
    ROUND(oi.quantity * oi.unit_price, 2) AS line_total,
    p.amount AS order_payment_amount
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN MenuItems mi ON oi.item_id = mi.item_id
JOIN Payments p ON o.order_id = p.order_id
WHERE c.customer_id = 1;

-- Optional index verification commands for SQLiteOnline:
-- PRAGMA index_list('Orders');
-- PRAGMA index_list('OrderItems');
-- PRAGMA index_list('Payments');
