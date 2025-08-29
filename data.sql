
-- data.sql
USE photography_business;

-- Clients
INSERT INTO clients (first_name, last_name, email, phone, preferred_contact, city, state, postal_code) VALUES
('Alice','Brown','alice.brown@example.com','555-1001','email','Seattle','WA','98101'),
('David','Green','david.green@example.com','555-1002','phone','Bellevue','WA','98004'),
('Maria','Lopez','maria.lopez@example.com','555-1003','sms','Tacoma','WA','98402'),
('John','Smith','john.smith@example.com','555-1004','email','Redmond','WA','98052'),
('Nina','Patel','nina.patel@example.com','555-1005','sms','Kirkland','WA','98033'),
('Omar','Hassan','omar.hassan@example.com','555-1006','email','Lynnwood','WA','98036');

-- Photographers
INSERT INTO photographers (first_name, last_name, email, phone, hire_date, rate_per_hour) VALUES
('Riley','Chen','riley.chen@studio.com','555-2001','2023-02-01',65.00),
('Sofia','Martins','sofia.martins@studio.com','555-2002','2022-08-15',70.00),
('Ethan','Park','ethan.park@studio.com','555-2003','2024-05-20',60.00);

-- Services
INSERT INTO services (service_name, description, base_price, duration_minutes, active) VALUES
('Portrait Basic','30-minute portrait session',200.00,30,1),
('Portrait Premium','60-minute portrait session',350.00,60,1),
('Wedding Half Day','Up to 4 hours wedding coverage',1500.00,240,1),
('Wedding Full Day','Up to 8 hours wedding coverage',2800.00,480,1),
('Event Coverage','Per-hour event coverage',180.00,60,1);

-- Locations
INSERT INTO locations (location_name, address_line1, city, state, postal_code) VALUES
('Main Studio','123 Studio Ave','Seattle','WA','98101'),
('Downtown Park','456 Park Rd','Seattle','WA','98104'),
('Bellevue Venue','789 Venue St','Bellevue','WA','98004');

-- Bookings (2025 sample dates)
INSERT INTO bookings (client_id, photographer_id, location_id, session_datetime, status, notes) VALUES
(1, 1, 1, '2025-03-05 10:00:00', 'Completed', 'Portrait basic'),
(2, 2, 3, '2025-04-12 14:00:00', 'Completed', 'Wedding half day'),
(3, 2, 2, '2025-05-20 16:00:00', 'Completed', 'Portrait premium'),
(1, 3, 1, '2025-06-10 11:00:00', 'Canceled',  'Client canceled'),
(4, 1, 1, '2025-06-25 09:00:00', 'Completed', 'Event coverage 2 hours'),
(5, 3, 2, '2025-07-04 15:00:00', 'Scheduled', 'Portrait premium upcoming'),
(6, 1, 3, '2025-07-18 13:00:00', 'Completed', 'Wedding full day'),
(2, 2, 2, '2025-08-05 12:00:00', 'Completed', 'Portrait basic'),
(3, 3, 1, '2025-09-01 10:00:00', 'Scheduled', 'Event coverage upcoming'),
(1, 1, 2, '2025-09-20 10:00:00', 'Scheduled', 'Portrait premium upcoming');

-- Booking services (snapshot prices)
-- booking 1: Alice portrait basic x1 @200
INSERT INTO booking_services (booking_id, service_id, quantity, price_each) VALUES
(1, 1, 1, 200.00),
-- booking 2: David wedding half day x1 @1500
(2, 3, 1, 1500.00),
-- booking 3: Maria portrait premium x1 @350
(3, 2, 1, 350.00),
-- booking 4: canceled - no charges
-- booking 5: John event coverage 2h @180
(5, 5, 2, 180.00),
-- booking 6: Nina portrait premium upcoming
(6, 2, 1, 350.00),
-- booking 7: Omar wedding full day x1 @2800
(7, 4, 1, 2800.00),
-- booking 8: David portrait basic x1 @200
(8, 1, 1, 200.00),
-- booking 9: Maria event coverage 3h upcoming
(9, 5, 3, 180.00),
-- booking 10: Alice portrait premium upcoming
(10, 2, 1, 350.00);

-- Invoices (assume 10% tax, some paid)
-- For simplicity, totals = subtotal + tax - discount; subtotal = SUM(quantity*price_each)
-- booking 1: subtotal 200, tax 20, total 220 -> Paid
INSERT INTO invoices (booking_id, issue_date, due_date, status, subtotal, tax_amount, discount_amount, total) VALUES
(1, '2025-03-05', '2025-03-12', 'Paid', 200.00, 20.00, 0.00, 220.00),
-- booking 2: subtotal 1500, tax 150, total 1650 -> Paid
(2, '2025-04-12', '2025-04-26', 'Paid', 1500.00, 150.00, 0.00, 1650.00),
-- booking 3: subtotal 350, tax 35, total 385 -> Paid
(3, '2025-05-20', '2025-05-27', 'Paid', 350.00, 35.00, 0.00, 385.00),
-- booking 4: canceled -> no invoice
-- booking 5: subtotal 360, tax 36, total 396 -> Sent (unpaid yet)
(5, '2025-06-25', '2025-07-09', 'Sent', 360.00, 36.00, 0.00, 396.00),
-- booking 6: upcoming -> Draft
(6, '2025-07-04', '2025-07-18', 'Draft', 350.00, 35.00, 0.00, 385.00),
-- booking 7: subtotal 2800, tax 280, total 3080 -> Paid
(7, '2025-07-18', '2025-08-01', 'Paid', 2800.00, 280.00, 0.00, 3080.00),
-- booking 8: subtotal 200, tax 20, total 220 -> Paid
(8, '2025-08-05', '2025-08-19', 'Paid', 200.00, 20.00, 0.00, 220.00),
-- booking 9: upcoming -> Sent
(9, '2025-09-01', '2025-09-15', 'Sent', 540.00, 54.00, 0.00, 594.00),
-- booking 10: upcoming -> Sent
(10, '2025-09-20', '2025-10-04', 'Sent', 350.00, 35.00, 0.00, 385.00);

-- Payments (sum to total for Paid invoices)
INSERT INTO payments (invoice_id, payment_date, amount, method, transaction_ref) VALUES
(1, '2025-03-06', 220.00, 'Card', 'TXN-P-0001'),
(2, '2025-04-20', 1650.00, 'BankTransfer', 'TXN-P-0002'),
(3, '2025-05-22', 385.00, 'Online', 'TXN-P-0003'),
(7, '2025-07-25', 3080.00, 'Card', 'TXN-P-0004'),
(8, '2025-08-06', 220.00, 'Cash', 'TXN-P-0005');

-- Photos (a few per completed booking)
INSERT INTO photos (booking_id, file_path, taken_at, is_selected) VALUES
(1, 'photos/2025/03/05/alice_1.jpg','2025-03-05 10:30:00',1),
(1, 'photos/2025/03/05/alice_2.jpg','2025-03-05 10:45:00',0),
(2, 'photos/2025/04/12/david_wed_1.jpg','2025-04-12 16:00:00',1),
(2, 'photos/2025/04/12/david_wed_2.jpg','2025-04-12 17:15:00',1),
(3, 'photos/2025/05/20/maria_portrait_1.jpg','2025-05-20 16:30:00',1),
(5, 'photos/2025/06/25/john_event_1.jpg','2025-06-25 10:00:00',0),
(7, 'photos/2025/07/18/omar_wed_1.jpg','2025-07-18 15:00:00',1),
(8, 'photos/2025/08/05/david_portrait_1.jpg','2025-08-05 12:30:00',1);

-- Tags
INSERT INTO tags (tag_name) VALUES
('outdoor'),
('studio'),
('wedding'),
('portrait'),
('family');

-- Photo tags
INSERT INTO photo_tags (photo_id, tag_id) VALUES
(1, 4),
(2, 2),
(3, 3),
(4, 3),
(5, 4),
(6, 1),
(7, 3),
(8, 4);
