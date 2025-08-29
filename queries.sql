
-- queries.sql
USE photography_business;

-- 1) List bookings with client and photographer names and total line-item amount
SELECT 
    b.booking_id,
    DATE(b.session_datetime) AS session_date,
    CONCAT(c.first_name, ' ', c.last_name) AS client_name,
    CONCAT(p.first_name, ' ', p.last_name) AS photographer_name,
    COALESCE(SUM(bs.quantity * bs.price_each), 0) AS booking_subtotal
FROM bookings b
JOIN clients c ON c.client_id = b.client_id
JOIN photographers p ON p.photographer_id = b.photographer_id
LEFT JOIN booking_services bs ON bs.booking_id = b.booking_id
GROUP BY b.booking_id, session_date, client_name, photographer_name
ORDER BY session_date DESC;

-- 2) Monthly revenue (paid payments) for 2025
SELECT 
    DATE_FORMAT(payment_date, '%Y-%m') AS year_month,
    SUM(amount) AS revenue_paid
FROM payments
WHERE payment_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY year_month;

-- 3) Repeat clients (more than 1 booking)
SELECT 
    c.client_id,
    CONCAT(c.first_name,' ',c.last_name) AS client_name,
    COUNT(b.booking_id) AS bookings_count
FROM clients c
JOIN bookings b ON b.client_id = c.client_id
GROUP BY c.client_id, client_name
HAVING COUNT(b.booking_id) > 1
ORDER BY bookings_count DESC, client_name;

-- 4) Top services by revenue (paid only)
SELECT 
    s.service_name,
    SUM(bs.quantity * bs.price_each) AS revenue
FROM booking_services bs
JOIN services s ON s.service_id = bs.service_id
JOIN invoices i ON i.booking_id = bs.booking_id AND i.status = 'Paid'
GROUP BY s.service_name
ORDER BY revenue DESC;

-- 5) Outstanding balances (using view)
SELECT * FROM v_outstanding_invoices;
