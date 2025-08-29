
-- schema.sql
-- Photography Business Database Schema (MySQL 8+)
-- Engine/charset defaults
SET NAMES utf8mb4;
SET time_zone = '+00:00';

DROP DATABASE IF EXISTS photography_business;
CREATE DATABASE photography_business CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE photography_business;

-- Clients: people who book sessions
CREATE TABLE clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(25),
    preferred_contact ENUM('email','phone','sms') DEFAULT 'email',
    address_line1 VARCHAR(120),
    address_line2 VARCHAR(120),
    city VARCHAR(80),
    state VARCHAR(50),
    postal_code VARCHAR(20),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Photographers: staff
CREATE TABLE photographers (
    photographer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(25),
    hire_date DATE NOT NULL,
    rate_per_hour DECIMAL(10,2) NOT NULL CHECK (rate_per_hour >= 0)
) ENGINE=InnoDB;

-- Services/packages offered
CREATE TABLE services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT,
    base_price DECIMAL(10,2) NOT NULL CHECK (base_price >= 0),
    duration_minutes INT NOT NULL CHECK (duration_minutes > 0),
    active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- Locations (studio or on-site)
CREATE TABLE locations (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    location_name VARCHAR(100) NOT NULL,
    address_line1 VARCHAR(120),
    address_line2 VARCHAR(120),
    city VARCHAR(80),
    state VARCHAR(50),
    postal_code VARCHAR(20)
) ENGINE=InnoDB;

-- Bookings (one client, one photographer, may have multiple services)
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    photographer_id INT NOT NULL,
    location_id INT,
    session_datetime DATETIME NOT NULL,
    status ENUM('Scheduled','Completed','Canceled') NOT NULL DEFAULT 'Scheduled',
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_client FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_photographer FOREIGN KEY (photographer_id) REFERENCES photographers(photographer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_location FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_bookings_session_datetime (session_datetime),
    INDEX idx_bookings_status (status)
) ENGINE=InnoDB;

-- Booking line items (many-to-many bookings<->services)
CREATE TABLE booking_services (
    booking_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    price_each DECIMAL(10,2) NOT NULL CHECK (price_each >= 0),
    PRIMARY KEY (booking_id, service_id),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_bs_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Invoices (1-to-1 with a booking for simplicity)
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    status ENUM('Draft','Sent','Paid','Void','Overdue') NOT NULL DEFAULT 'Draft',
    subtotal DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    tax_amount DECIMAL(10,2) NOT NULL CHECK (tax_amount >= 0),
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
    total DECIMAL(10,2) NOT NULL CHECK (total >= 0),
    CONSTRAINT fk_invoices_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_invoices_status (status),
    INDEX idx_invoices_due_date (due_date)
) ENGINE=InnoDB;

-- Payments linked to invoices
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    method ENUM('Cash','Card','BankTransfer','Online') NOT NULL,
    transaction_ref VARCHAR(100),
    CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_payments_invoice (invoice_id),
    INDEX idx_payments_date (payment_date)
) ENGINE=InnoDB;

-- Photos captured for a booking
CREATE TABLE photos (
    photo_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    taken_at DATETIME,
    is_selected TINYINT(1) NOT NULL DEFAULT 0,
    CONSTRAINT fk_photos_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_photos_booking (booking_id)
) ENGINE=InnoDB;

-- Tagging for photos
CREATE TABLE tags (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    tag_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE photo_tags (
    photo_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (photo_id, tag_id),
    CONSTRAINT fk_pt_photo FOREIGN KEY (photo_id) REFERENCES photos(photo_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pt_tag FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
