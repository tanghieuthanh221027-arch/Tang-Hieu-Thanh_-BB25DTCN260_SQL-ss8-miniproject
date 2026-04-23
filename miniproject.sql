CREATE DATABASE Sales_Management_System;
USE Sales_Management_System;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender ENUM('Male', 'Female', 'Other'),
    birth_date DATE
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(12,2) NOT NULL CHECK (price > 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Orders_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

INSERT INTO Categories (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Thực phẩm'),
('Sách');

INSERT INTO Customers (full_name, email, gender, birth_date) VALUES
('Nguyen Van A', 'a@gmail.com', 'Male', '2000-01-01'),
('Tran Thi B', 'b@gmail.com', 'Female', '1995-05-10'),
('Le Van C', 'c@gmail.com', 'Male', '2005-03-20'),
('Pham Thi D', 'd@gmail.com', 'Female', '1990-07-15'),
('Hoang Van E', 'e@gmail.com', 'Male', '2010-09-09');

INSERT INTO Products (product_name, price, category_id) VALUES
('Máy tính bảng', 10000000, 1),
('Chuột', 300000, 1),

('Áo khoác', 2000000, 2),
('Giày sneaker', 1500000, 2),

('Máy giặt', 7000000, 3),
('Tủ lạnh', 15000000, 3),

('Hamburger', 100000, 4),
('Trà sữa', 50000, 4),

('Sách Python', 200000, 5),
('Sách Java', 300000, 5);

INSERT INTO Orders (customer_id, order_date) VALUES
(1, '2024-01-01'),
(2, '2024-02-01'),
(2, '2024-03-01'),
(3, '2024-04-01'),
(1, '2024-05-01');

INSERT INTO Orders_Detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 15000000),
(1, 2, 1, 10000000),
(2, 4, 2, 200000),
(2, 5, 1, 500000),
(3, 3, 2, 2000000),
(4, 6, 1, 1200000),
(5, 2, 1, 10000000),
(5, 7, 3, 100000);

UPDATE Products 
SET price = 500000000 
WHERE product_id = 1;

UPDATE Customers
SET email = 'tht@gmail.com'
WHERE customer_id = 2;

SELECT full_name,email,
    CASE 
        WHEN gender = 'Male' THEN 'Nam'
        WHEN gender = 'Female' THEN 'Nữ'
        ELSE 'Khác'
    END AS gender
FROM Customers;

SELECT full_name,email,YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customers
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id,c.full_name,o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id;

SELECT c.category_id,c.category_name,COUNT(p.product_id) AS total_product
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT product_name,price
FROM Products
WHERE price > (
    SELECT AVG(price)
    FROM Products
);

SELECT c.full_name,c.email
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders o
    WHERE o.customer_id = c.customer_id
);

SELECT c.category_id,c.category_name , SUM(od.quantity * od.unit_price) AS revenue
FROM Categories c
JOIN Products p ON c.category_id = p.category_id
JOIN Orders_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(category_revenue) * 1.2
    FROM (
        SELECT SUM(od2.quantity * od2.unit_price) AS category_revenue
        FROM Categories c2
        JOIN Products p2 ON c2.category_id = p2.category_id
        JOIN Orders_Detail od2 ON p2.product_id = od2.product_id
        GROUP BY c2.category_id
    ) AS t
);

SELECT * FROM Products p1
WHERE price = (
	SELECT MAX(p2.price)
    FROM Products p2
    WHERE p1.category_id = p2.category_id
);

SELECT full_name
FROM Customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM Orders o
    WHERE o.order_id IN (
        SELECT od.order_id
        FROM Orders_Detail od
        WHERE od.product_id IN (
            SELECT p.product_id
            FROM Products p
            WHERE p.category_id = (
                SELECT category_id
                FROM Categories
                WHERE category_name = 'Điện tử'
            )
        )
    )
);