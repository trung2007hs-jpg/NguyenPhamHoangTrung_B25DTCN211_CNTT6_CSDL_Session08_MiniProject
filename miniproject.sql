DROP DATABASE sales_management; 
CREATE DATABASE sales_management;
USE sales_management;

-- Customer
CREATE TABLE Customer(
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    gender TINYINT NOT NULL, -- 0 Nam, 1 Nữ
    birth_date DATE NOT NULL
);

-- Category
CREATE TABLE Category(
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(255) NOT NULL
);

-- Product
CREATE TABLE Product(
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(18, 2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

-- Orders
CREATE TABLE Orders(
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

-- Order_Detail
CREATE TABLE Order_Detail(
	order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    order_detail_price DECIMAL(18, 2),
    UNIQUE (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (full_name, email, gender, birth_date) VALUES
('Nguyễn Văn A', 'a@gmail.com', 0, '2002-05-10'),
('Trần Thị B', 'b@gmail.com', 1, '2005-07-15'),
('Lê Văn C', 'c@gmail.com', 0, '1998-03-20'),
('Phạm Thị D', 'd@gmail.com', 1, '2000-12-01'),
('Hoàng Văn E', 'e@gmail.com', 0, '2003-08-25'),
('Đặng Thị F', 'f@gmail.com', 1, '1995-01-01');

INSERT INTO Category (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Thực phẩm'),
('Sách'),
('Gia dụng');

INSERT INTO Product (product_name, price, category_id) VALUES
('iPhone 13', 20000000, 1),
('Samsung TV', 15000000, 1),
('Áo thun', 200000, 2),
('Quần jean', 400000, 2),
('Bánh mì', 20000, 3),
('Sữa tươi', 30000, 3),
('Sách SQL', 150000, 4),
('Truyện tranh', 50000, 4),
('Nồi cơm điện', 1200000, 5),
('Quạt điện', 500000, 5);

INSERT INTO Orders (customer_id, order_date) VALUES
(1, '2024-03-01'),
(2, '2024-03-02'),
(3, '2024-03-03'),
(1, '2024-03-05'),
(4, '2024-03-06'),
(5, '2024-03-07');

INSERT INTO Order_Detail (order_id, product_id, quantity, order_detail_price) VALUES
(1, 1, 1, 20000000),
(1, 3, 2, 200000),
(2, 2, 1, 15000000),
(3, 5, 5, 20000),
(4, 4, 1, 400000),
(5, 9, 1, 1200000),
(6, 7, 2, 150000);

-- PHẦN III – CẬP NHẬT
-- Cập nhật giá sản phẩm
UPDATE Product
SET price = 18000000
WHERE product_name = 'iPhone 13';
-- Cập nhật email khách hàng
UPDATE Customer
SET email = 'new_a@gmail.com'
WHERE customer_id = 1;

-- PHẦN IV – XÓA
-- Xóa chi tiết đơn hàng không hợp lệ
DELETE FROM Order_Detail
WHERE order_detail_id = 7;

-- PHẦN V – TRUY VẤN
-- 1. CASE + AS (hiển thị giới tính)
SELECT 
    full_name AS 'Họ tên',
    email AS 'Email',
    CASE 
        WHEN gender = 0 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM Customer;

-- 2. 3 khách hàng trẻ nhất
SELECT 
    full_name,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

-- 3. INNER JOIN (đơn hàng + khách hàng)
SELECT 
    o.order_id,
    c.full_name,
    o.order_date
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

-- 4. GROUP BY + HAVING
SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

-- 5. Scalar Subquery (giá > trung bình)
SELECT product_name, price
FROM Product
WHERE price > (
    SELECT AVG(price) FROM Product
);

-- 6. Column Subquery (khách chưa mua)
SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id FROM Orders
);

-- 7. Subquery + HAVING (doanh thu > 120% trung bình)
SELECT c.category_name, SUM(od.quantity * od.order_detail_price) AS revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_name
HAVING SUM(od.quantity * od.order_detail_price) > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(od2.quantity * od2.order_detail_price) AS total_revenue
        FROM Category c2
        JOIN Product p2 ON c2.category_id = p2.category_id
        JOIN Order_Detail od2 ON p2.product_id = od2.product_id
        GROUP BY c2.category_id
    ) AS temp
);

-- 8. Correlated Subquery (giá cao nhất mỗi danh mục)
SELECT *
FROM Product p
WHERE price = (
    SELECT MAX(price)
    FROM Product
    WHERE category_id = p.category_id
);

-- 9. Truy vấn lồng nhiều cấp (khách VIP mua Điện tử)
-- Giả sử VIP = tổng tiền > 10 triệu
SELECT full_name
FROM Customer
WHERE customer_id IN (
    SELECT o.customer_id
    FROM Orders o
    WHERE o.order_id IN (
        SELECT od.order_id
        FROM Order_Detail od
        WHERE od.product_id IN (
            SELECT p.product_id
            FROM Product p
            WHERE p.category_id = (
                SELECT category_id 
                FROM Category 
                WHERE category_name = 'Điện tử'
            )
        )
    )
)
AND customer_id IN (
    SELECT o.customer_id
    FROM Orders o
    JOIN Order_Detail od ON o.order_id = od.order_id
    GROUP BY o.customer_id
    HAVING SUM(od.quantity * od.order_detail_price) > 10000000
);