
-- views.sql
USE photography_business;

-- Upcoming bookings view (from today forward)
CREATE OR REPLACE VIEW v_upcoming_bookings AS
SELECT 
    b.booking_id,
    b.session_datetime,
    b.status,
    CONCAT(c.first_name, ' ', c.last_name) AS client_name,
    CONCAT(p.first_name, ' ', p.last_name) AS photographer_name,
    l.location_name
FROM bookings b
JOIN clients c ON b.client_id = c.client_id
JOIN photographers p ON b.photographer_id = p.photographer_id
LEFT JOIN locations l ON b.location_id = l.location_id
WHERE b.session_datetime >= CURRENT_DATE()
ORDER BY b.session_datetime;

-- Revenue by service (paid only)
CREATE OR REPLACE VIEW v_revenue_by_service AS
SELECT 
    s.service_id,
    s.service_name,
    SUM(bs.quantity * bs.price_each) AS gross_service_amount
FROM booking_services bs
JOIN services s ON s.service_id = bs.service_id
JOIN bookings b ON b.booking_id = bs.booking_id AND b.status IN ('Completed','Scheduled')
JOIN invoices i ON i.booking_id = b.booking_id AND i.status = 'Paid'
GROUP BY s.service_id, s.service_name
ORDER BY gross_service_amount DESC;

-- Outstanding invoices (Sent or Overdue)
CREATE OR REPLACE VIEW v_outstanding_invoices AS
SELECT 
    i.invoice_id,
    i.booking_id,
    i.issue_date,
    i.due_date,
    i.status,
    i.total,
    COALESCE((SELECT SUM(amount) FROM payments p WHERE p.invoice_id = i.invoice_id), 0) AS total_paid,
    (i.total - COALESCE((SELECT SUM(amount) FROM payments p WHERE p.invoice_id = i.invoice_id), 0)) AS balance_due
FROM invoices i
WHERE i.status IN ('Sent','Overdue')
ORDER BY i.due_date;
