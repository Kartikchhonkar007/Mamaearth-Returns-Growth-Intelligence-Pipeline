
-- Mamaearth Returns & Growth Intelligence Pipeline

-- a) Total Orders, Revenue and Average Order Value

SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(o.quantity * p.price *
        (1 - COALESCE(o.discount_pct, 0) / 100)), 2) AS total_revenue,
    ROUND(AVG(o.quantity * p.price *
        (1 - COALESCE(o.discount_pct, 0) / 100)), 2) AS avg_order_value
FROM orders o
JOIN products p
    ON o.product_id = p.product_id;


-- b) Total Orders, Rated and Unrated Orders

SELECT
    COUNT(*) AS total_orders,
    COUNT(rating) AS rated_orders,
    COUNT(*) - COUNT(rating) AS unrated_orders
FROM orders;


-- c) Customers Who Have Never Placed an Order

SELECT
    c.customer_id,
    c.name
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- d) City-wise Return Rate

SELECT
    c.city,
    COUNT(o.order_id) AS total_orders,
    SUM(o.returned) AS returned_orders,
    ROUND(100.0 * SUM(o.returned) /
        COUNT(o.order_id), 1) AS return_rate
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.city
HAVING return_rate > 20
ORDER BY return_rate DESC;


-- e) Top 5 Customers by Spending

SELECT
    c.customer_id,
    c.name,
    ROUND(SUM(o.quantity * p.price *
        (1 - COALESCE(o.discount_pct, 0) / 100)), 2) AS total_spend
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN products p
    ON o.product_id = p.product_id
GROUP BY c.customer_id, c.name
ORDER BY total_spend DESC
LIMIT 5;


-- f) Category-wise Revenue

SELECT
    p.category,
    COUNT(o.order_id) AS total_orders,
    ROUND(SUM(o.quantity * p.price *
        (1 - COALESCE(o.discount_pct, 0) / 100)), 2) AS revenue
FROM products p
JOIN orders o
    ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY revenue DESC;


-- g) Find Customers Whose Names Start With A

SELECT
    customer_id,
    name
FROM customers
WHERE name LIKE 'A%';


-- h) Find Different Acquisition Sources

SELECT DISTINCT acquisition_source
FROM customers;


-- i) Assign Loyalty Tiers

UPDATE customers
SET loyalty_tier =
    CASE
        WHEN city_tier = 1 THEN 'Gold'
        ELSE 'Silver'
    END;


-- j) Count Customers in Each Loyalty Tier

SELECT
    loyalty_tier,
    COUNT(*) AS customer_count
FROM customers
GROUP BY loyalty_tier;
