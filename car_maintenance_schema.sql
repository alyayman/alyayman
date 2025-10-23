-- ============================================================
-- Car Maintenance Center Database Schema
-- Database: MySQL / MariaDB
-- Version: 1.0
-- ============================================================

-- Drop existing tables (in reverse order of dependencies)
DROP TABLE IF EXISTS PAYMENT;
DROP TABLE IF EXISTS INVOICE;
DROP TABLE IF EXISTS MAINTENANCE_REMINDER;
DROP TABLE IF EXISTS VEHICLE_SERVICE_HISTORY;
DROP TABLE IF EXISTS PURCHASE_ORDER_DETAIL;
DROP TABLE IF EXISTS PURCHASE_ORDER;
DROP TABLE IF EXISTS SERVICE_ORDER_PART;
DROP TABLE IF EXISTS SERVICE_ORDER_DETAIL;
DROP TABLE IF EXISTS SERVICE_ORDER;
DROP TABLE IF EXISTS APPOINTMENT;
DROP TABLE IF EXISTS SERVICE;
DROP TABLE IF EXISTS SERVICE_CATEGORY;
DROP TABLE IF EXISTS PART;
DROP TABLE IF EXISTS SUPPLIER;
DROP TABLE IF EXISTS VEHICLE;
DROP TABLE IF EXISTS EMPLOYEE;
DROP TABLE IF EXISTS CUSTOMER;

-- ============================================================
-- CUSTOMER Table
-- ============================================================
CREATE TABLE CUSTOMER (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_primary VARCHAR(20) NOT NULL,
    phone_secondary VARCHAR(20),
    address_street VARCHAR(200),
    address_city VARCHAR(100),
    address_state VARCHAR(50),
    address_zip VARCHAR(10),
    date_registered DATETIME DEFAULT CURRENT_TIMESTAMP,
    customer_type ENUM('individual', 'corporate') DEFAULT 'individual',
    notes TEXT,
    is_active BOOLEAN DEFAULT TRUE,

    INDEX idx_customer_email (email),
    INDEX idx_customer_phone (phone_primary),
    INDEX idx_customer_name (last_name, first_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- EMPLOYEE Table
-- ============================================================
CREATE TABLE EMPLOYEE (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) NOT NULL,
    role ENUM('mechanic', 'service_advisor', 'manager', 'cashier', 'admin') NOT NULL,
    specialty VARCHAR(100),
    hire_date DATE NOT NULL,
    hourly_rate DECIMAL(10,2),
    is_active BOOLEAN DEFAULT TRUE,
    certifications TEXT,

    INDEX idx_employee_role (role),
    INDEX idx_employee_name (last_name, first_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- VEHICLE Table
-- ============================================================
CREATE TABLE VEHICLE (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    vin VARCHAR(17) UNIQUE NOT NULL,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    year INT NOT NULL,
    color VARCHAR(30),
    engine_type VARCHAR(50),
    transmission_type ENUM('automatic', 'manual', 'cvt'),
    mileage_at_registration INT,
    current_mileage INT,
    date_registered DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    is_active BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,

    INDEX idx_vehicle_customer (customer_id),
    INDEX idx_vehicle_vin (vin),
    INDEX idx_vehicle_plate (license_plate),
    INDEX idx_vehicle_make_model (make, model),

    CONSTRAINT chk_year CHECK (year BETWEEN 1900 AND YEAR(CURDATE()) + 1),
    CONSTRAINT chk_mileage CHECK (current_mileage >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SUPPLIER Table
-- ============================================================
CREATE TABLE SUPPLIER (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address_street VARCHAR(200),
    address_city VARCHAR(100),
    address_state VARCHAR(50),
    address_zip VARCHAR(10),
    payment_terms VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,

    INDEX idx_supplier_name (supplier_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PART Table
-- ============================================================
CREATE TABLE PART (
    part_id INT AUTO_INCREMENT PRIMARY KEY,
    part_number VARCHAR(50) UNIQUE NOT NULL,
    part_name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(50),
    manufacturer VARCHAR(100),
    unit_cost DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity_in_stock INT DEFAULT 0,
    minimum_stock_level INT DEFAULT 0,
    location_shelf VARCHAR(50),
    supplier_id INT,
    is_active BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (supplier_id) REFERENCES SUPPLIER(supplier_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_part_number (part_number),
    INDEX idx_part_name (part_name),
    INDEX idx_part_stock (quantity_in_stock),
    INDEX idx_part_supplier (supplier_id),

    CONSTRAINT chk_part_cost CHECK (unit_cost >= 0),
    CONSTRAINT chk_part_price CHECK (unit_price >= 0),
    CONSTRAINT chk_part_stock CHECK (quantity_in_stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SERVICE_CATEGORY Table
-- ============================================================
CREATE TABLE SERVICE_CATEGORY (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,

    INDEX idx_category_name (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SERVICE Table
-- ============================================================
CREATE TABLE SERVICE (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    service_name VARCHAR(100) NOT NULL,
    description TEXT,
    estimated_duration_minutes INT,
    base_price DECIMAL(10,2) NOT NULL,
    requires_parts BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (category_id) REFERENCES SERVICE_CATEGORY(category_id) ON DELETE RESTRICT ON UPDATE CASCADE,

    INDEX idx_service_category (category_id),
    INDEX idx_service_name (service_name),

    CONSTRAINT chk_service_price CHECK (base_price >= 0),
    CONSTRAINT chk_service_duration CHECK (estimated_duration_minutes > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- APPOINTMENT Table
-- ============================================================
CREATE TABLE APPOINTMENT (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    customer_id INT NOT NULL,
    service_advisor_id INT,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status ENUM('scheduled', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show') DEFAULT 'scheduled',
    estimated_duration_minutes INT,
    notes TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (service_advisor_id) REFERENCES EMPLOYEE(employee_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_appointment_date (appointment_date, appointment_time),
    INDEX idx_appointment_vehicle (vehicle_id),
    INDEX idx_appointment_customer (customer_id),
    INDEX idx_appointment_status (status),
    INDEX idx_appointment_advisor (service_advisor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SERVICE_ORDER Table
-- ============================================================
CREATE TABLE SERVICE_ORDER (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT,
    vehicle_id INT NOT NULL,
    customer_id INT NOT NULL,
    service_advisor_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    start_time DATETIME,
    completion_time DATETIME,
    vehicle_mileage INT,
    status ENUM('pending', 'in_progress', 'completed', 'on_hold', 'cancelled') DEFAULT 'pending',
    priority ENUM('low', 'normal', 'high', 'urgent') DEFAULT 'normal',
    total_amount DECIMAL(10,2),
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_amount DECIMAL(10,2),
    final_amount DECIMAL(10,2),
    notes TEXT,
    warranty_expiry_date DATE,

    FOREIGN KEY (appointment_id) REFERENCES APPOINTMENT(appointment_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (service_advisor_id) REFERENCES EMPLOYEE(employee_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_order_date (order_date),
    INDEX idx_order_vehicle (vehicle_id),
    INDEX idx_order_customer (customer_id),
    INDEX idx_order_status (status),
    INDEX idx_order_appointment (appointment_id),

    CONSTRAINT chk_order_amounts CHECK (total_amount >= 0 AND discount_amount >= 0 AND tax_amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SERVICE_ORDER_DETAIL Table
-- ============================================================
CREATE TABLE SERVICE_ORDER_DETAIL (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    service_id INT NOT NULL,
    assigned_mechanic_id INT,
    quantity INT DEFAULT 1,
    service_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    start_time DATETIME,
    completion_time DATETIME,
    status ENUM('pending', 'in_progress', 'completed', 'on_hold') DEFAULT 'pending',
    notes TEXT,
    labor_hours DECIMAL(5,2),

    FOREIGN KEY (order_id) REFERENCES SERVICE_ORDER(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES SERVICE(service_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (assigned_mechanic_id) REFERENCES EMPLOYEE(employee_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_order_detail_order (order_id),
    INDEX idx_order_detail_service (service_id),
    INDEX idx_order_detail_mechanic (assigned_mechanic_id),

    CONSTRAINT chk_detail_price CHECK (service_price >= 0),
    CONSTRAINT chk_detail_quantity CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SERVICE_ORDER_PART Table
-- ============================================================
CREATE TABLE SERVICE_ORDER_PART (
    order_part_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    order_detail_id INT,
    part_id INT NOT NULL,
    quantity_used INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    notes TEXT,

    FOREIGN KEY (order_id) REFERENCES SERVICE_ORDER(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (order_detail_id) REFERENCES SERVICE_ORDER_DETAIL(order_detail_id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (part_id) REFERENCES PART(part_id) ON DELETE RESTRICT ON UPDATE CASCADE,

    INDEX idx_order_part_order (order_id),
    INDEX idx_order_part_detail (order_detail_id),
    INDEX idx_order_part_part (part_id),

    CONSTRAINT chk_part_quantity CHECK (quantity_used > 0),
    CONSTRAINT chk_part_unit_price CHECK (unit_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PURCHASE_ORDER Table
-- ============================================================
CREATE TABLE PURCHASE_ORDER (
    purchase_order_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    status ENUM('pending', 'ordered', 'partially_received', 'received', 'cancelled') DEFAULT 'pending',
    total_amount DECIMAL(10,2),
    notes TEXT,
    created_by INT,

    FOREIGN KEY (supplier_id) REFERENCES SUPPLIER(supplier_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (created_by) REFERENCES EMPLOYEE(employee_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_po_supplier (supplier_id),
    INDEX idx_po_date (order_date),
    INDEX idx_po_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PURCHASE_ORDER_DETAIL Table
-- ============================================================
CREATE TABLE PURCHASE_ORDER_DETAIL (
    po_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_order_id INT NOT NULL,
    part_id INT NOT NULL,
    quantity_ordered INT NOT NULL,
    quantity_received INT DEFAULT 0,
    unit_cost DECIMAL(10,2) NOT NULL,
    total_cost DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (purchase_order_id) REFERENCES PURCHASE_ORDER(purchase_order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (part_id) REFERENCES PART(part_id) ON DELETE RESTRICT ON UPDATE CASCADE,

    INDEX idx_po_detail_po (purchase_order_id),
    INDEX idx_po_detail_part (part_id),

    CONSTRAINT chk_po_quantity CHECK (quantity_ordered > 0 AND quantity_received >= 0),
    CONSTRAINT chk_po_cost CHECK (unit_cost >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- VEHICLE_SERVICE_HISTORY Table
-- ============================================================
CREATE TABLE VEHICLE_SERVICE_HISTORY (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    order_id INT NOT NULL,
    service_date DATE NOT NULL,
    service_description TEXT,
    mileage INT,
    next_service_due_date DATE,
    next_service_due_mileage INT,

    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (order_id) REFERENCES SERVICE_ORDER(order_id) ON DELETE CASCADE ON UPDATE CASCADE,

    INDEX idx_history_vehicle (vehicle_id),
    INDEX idx_history_date (service_date),
    INDEX idx_history_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- MAINTENANCE_REMINDER Table
-- ============================================================
CREATE TABLE MAINTENANCE_REMINDER (
    reminder_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    service_id INT,
    last_service_date DATE,
    last_service_mileage INT,
    next_due_date DATE,
    next_due_mileage INT,
    reminder_sent BOOLEAN DEFAULT FALSE,
    reminder_sent_date DATETIME,
    status ENUM('active', 'completed', 'cancelled') DEFAULT 'active',

    FOREIGN KEY (vehicle_id) REFERENCES VEHICLE(vehicle_id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES SERVICE(service_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_reminder_vehicle (vehicle_id),
    INDEX idx_reminder_due_date (next_due_date),
    INDEX idx_reminder_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- INVOICE Table
-- ============================================================
CREATE TABLE INVOICE (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    invoice_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    due_date DATE,
    subtotal DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_rate DECIMAL(5,2),
    tax_amount DECIMAL(10,2),
    total_amount DECIMAL(10,2) NOT NULL,
    amount_paid DECIMAL(10,2) DEFAULT 0,
    balance_due DECIMAL(10,2),
    status ENUM('draft', 'sent', 'paid', 'partially_paid', 'overdue', 'cancelled') DEFAULT 'draft',
    notes TEXT,

    FOREIGN KEY (order_id) REFERENCES SERVICE_ORDER(order_id) ON DELETE RESTRICT ON UPDATE CASCADE,

    INDEX idx_invoice_number (invoice_number),
    INDEX idx_invoice_date (invoice_date),
    INDEX idx_invoice_status (status),
    INDEX idx_invoice_order (order_id),

    CONSTRAINT chk_invoice_amounts CHECK (subtotal >= 0 AND total_amount >= 0 AND amount_paid >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- PAYMENT Table
-- ============================================================
CREATE TABLE PAYMENT (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('cash', 'credit_card', 'debit_card', 'check', 'bank_transfer', 'other') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    reference_number VARCHAR(100),
    processed_by INT,
    notes TEXT,

    FOREIGN KEY (invoice_id) REFERENCES INVOICE(invoice_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (processed_by) REFERENCES EMPLOYEE(employee_id) ON DELETE SET NULL ON UPDATE CASCADE,

    INDEX idx_payment_invoice (invoice_id),
    INDEX idx_payment_date (payment_date),
    INDEX idx_payment_method (payment_method),

    CONSTRAINT chk_payment_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Sample Data Insertion (Optional)
-- ============================================================

-- Insert Sample Customers
INSERT INTO CUSTOMER (first_name, last_name, email, phone_primary, address_city, address_state, customer_type) VALUES
('John', 'Doe', 'john.doe@email.com', '555-0101', 'Los Angeles', 'CA', 'individual'),
('Jane', 'Smith', 'jane.smith@email.com', '555-0102', 'San Francisco', 'CA', 'individual'),
('Acme Corp', 'Fleet', 'fleet@acmecorp.com', '555-0103', 'San Diego', 'CA', 'corporate');

-- Insert Sample Employees
INSERT INTO EMPLOYEE (first_name, last_name, email, phone, role, specialty, hire_date, hourly_rate) VALUES
('Mike', 'Johnson', 'mike.j@carmaintenance.com', '555-0201', 'mechanic', 'Engine Specialist', '2020-01-15', 35.00),
('Sarah', 'Williams', 'sarah.w@carmaintenance.com', '555-0202', 'service_advisor', 'Customer Relations', '2019-06-01', 28.00),
('Tom', 'Brown', 'tom.b@carmaintenance.com', '555-0203', 'mechanic', 'Brake Systems', '2021-03-10', 32.00),
('Lisa', 'Davis', 'lisa.d@carmaintenance.com', '555-0204', 'cashier', NULL, '2022-01-05', 22.00);

-- Insert Sample Service Categories
INSERT INTO SERVICE_CATEGORY (category_name, description) VALUES
('Oil Change', 'Engine oil and filter replacement services'),
('Brake Service', 'Brake inspection, repair, and replacement'),
('Tire Service', 'Tire rotation, balancing, and replacement'),
('Diagnostic', 'Computer diagnostics and troubleshooting'),
('Transmission', 'Transmission service and repair'),
('Engine Repair', 'Engine diagnostics and major repairs');

-- Insert Sample Services
INSERT INTO SERVICE (category_id, service_name, description, estimated_duration_minutes, base_price, requires_parts) VALUES
(1, 'Basic Oil Change', 'Standard oil and filter change', 30, 39.99, TRUE),
(1, 'Synthetic Oil Change', 'Premium synthetic oil change', 30, 69.99, TRUE),
(2, 'Brake Pad Replacement (Front)', 'Replace front brake pads', 90, 150.00, TRUE),
(2, 'Brake Inspection', 'Complete brake system inspection', 30, 29.99, FALSE),
(3, 'Tire Rotation', 'Rotate all four tires', 45, 29.99, FALSE),
(4, 'Computer Diagnostic', 'OBD-II diagnostic scan', 60, 89.99, FALSE);

-- Insert Sample Suppliers
INSERT INTO SUPPLIER (supplier_name, contact_person, email, phone, address_city, address_state) VALUES
('AutoParts Plus', 'Robert Miller', 'robert@autopartsplus.com', '555-0301', 'Chicago', 'IL'),
('Premium Parts Co', 'Nancy Wilson', 'nancy@premiumparts.com', '555-0302', 'Houston', 'TX');

-- Insert Sample Parts
INSERT INTO PART (part_number, part_name, description, category, manufacturer, unit_cost, unit_price, quantity_in_stock, minimum_stock_level, supplier_id) VALUES
('OIL-5W30-QT', '5W-30 Motor Oil (Quart)', 'Conventional 5W-30 motor oil', 'Oil Filter', 'Valvoline', 4.50, 8.99, 100, 20, 1),
('FILTER-OIL-001', 'Oil Filter - Standard', 'Standard oil filter', 'Oil Filter', 'Fram', 3.00, 7.99, 75, 15, 1),
('BRAKE-PAD-F01', 'Front Brake Pads', 'Ceramic brake pads for front axle', 'Brake Pad', 'Bosch', 35.00, 79.99, 30, 10, 2),
('BRAKE-ROTOR-F01', 'Front Brake Rotor', 'Front disc brake rotor', 'Brake Rotor', 'ACDelco', 45.00, 99.99, 20, 5, 2);

-- ============================================================
-- Useful Views
-- ============================================================

-- View: Active Appointments for Today
CREATE OR REPLACE VIEW v_todays_appointments AS
SELECT
    a.appointment_id,
    a.appointment_time,
    a.status,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.phone_primary,
    v.make,
    v.model,
    v.year,
    v.license_plate,
    CONCAT(e.first_name, ' ', e.last_name) AS service_advisor
FROM APPOINTMENT a
JOIN CUSTOMER c ON a.customer_id = c.customer_id
JOIN VEHICLE v ON a.vehicle_id = v.vehicle_id
LEFT JOIN EMPLOYEE e ON a.service_advisor_id = e.employee_id
WHERE a.appointment_date = CURDATE()
    AND a.status NOT IN ('cancelled', 'no_show')
ORDER BY a.appointment_time;

-- View: Outstanding Invoices
CREATE OR REPLACE VIEW v_outstanding_invoices AS
SELECT
    i.invoice_id,
    i.invoice_number,
    i.invoice_date,
    i.due_date,
    i.total_amount,
    i.amount_paid,
    i.balance_due,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone_primary,
    DATEDIFF(CURDATE(), i.due_date) AS days_overdue
FROM INVOICE i
JOIN SERVICE_ORDER so ON i.order_id = so.order_id
JOIN CUSTOMER c ON so.customer_id = c.customer_id
WHERE i.status IN ('sent', 'partially_paid', 'overdue')
    AND i.balance_due > 0
ORDER BY i.due_date;

-- View: Low Stock Parts
CREATE OR REPLACE VIEW v_low_stock_parts AS
SELECT
    p.part_id,
    p.part_number,
    p.part_name,
    p.quantity_in_stock,
    p.minimum_stock_level,
    p.unit_cost,
    s.supplier_name,
    s.phone AS supplier_phone
FROM PART p
LEFT JOIN SUPPLIER s ON p.supplier_id = s.supplier_id
WHERE p.quantity_in_stock <= p.minimum_stock_level
    AND p.is_active = TRUE
ORDER BY (p.minimum_stock_level - p.quantity_in_stock) DESC;

-- View: Vehicle Service Summary
CREATE OR REPLACE VIEW v_vehicle_service_summary AS
SELECT
    v.vehicle_id,
    v.vin,
    v.license_plate,
    v.make,
    v.model,
    v.year,
    CONCAT(c.first_name, ' ', c.last_name) AS owner_name,
    COUNT(so.order_id) AS total_services,
    MAX(so.order_date) AS last_service_date,
    SUM(so.final_amount) AS lifetime_revenue
FROM VEHICLE v
JOIN CUSTOMER c ON v.customer_id = c.customer_id
LEFT JOIN SERVICE_ORDER so ON v.vehicle_id = so.vehicle_id AND so.status = 'completed'
GROUP BY v.vehicle_id, v.vin, v.license_plate, v.make, v.model, v.year, owner_name;

-- View: Mechanic Performance
CREATE OR REPLACE VIEW v_mechanic_performance AS
SELECT
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS mechanic_name,
    e.specialty,
    COUNT(sod.order_detail_id) AS total_jobs,
    SUM(sod.labor_hours) AS total_labor_hours,
    AVG(sod.labor_hours) AS avg_hours_per_job,
    COUNT(CASE WHEN sod.status = 'completed' THEN 1 END) AS completed_jobs,
    COUNT(CASE WHEN sod.status IN ('pending', 'in_progress') THEN 1 END) AS active_jobs
FROM EMPLOYEE e
LEFT JOIN SERVICE_ORDER_DETAIL sod ON e.employee_id = sod.assigned_mechanic_id
WHERE e.role = 'mechanic' AND e.is_active = TRUE
GROUP BY e.employee_id, mechanic_name, e.specialty;

-- ============================================================
-- Stored Procedures
-- ============================================================

DELIMITER //

-- Procedure: Calculate Service Order Total
CREATE PROCEDURE sp_calculate_order_total(IN p_order_id INT)
BEGIN
    DECLARE v_services_total DECIMAL(10,2);
    DECLARE v_parts_total DECIMAL(10,2);
    DECLARE v_discount DECIMAL(10,2);
    DECLARE v_tax_rate DECIMAL(5,2);
    DECLARE v_tax_amount DECIMAL(10,2);
    DECLARE v_final_amount DECIMAL(10,2);

    -- Calculate services total
    SELECT COALESCE(SUM((service_price * quantity) - discount_amount), 0)
    INTO v_services_total
    FROM SERVICE_ORDER_DETAIL
    WHERE order_id = p_order_id;

    -- Calculate parts total
    SELECT COALESCE(SUM(total_price), 0)
    INTO v_parts_total
    FROM SERVICE_ORDER_PART
    WHERE order_id = p_order_id;

    -- Get discount from service order
    SELECT COALESCE(discount_amount, 0)
    INTO v_discount
    FROM SERVICE_ORDER
    WHERE order_id = p_order_id;

    -- Calculate totals (assuming 8.5% tax rate)
    SET v_tax_rate = 8.5;
    SET v_tax_amount = ((v_services_total + v_parts_total - v_discount) * v_tax_rate / 100);
    SET v_final_amount = (v_services_total + v_parts_total - v_discount + v_tax_amount);

    -- Update service order
    UPDATE SERVICE_ORDER
    SET total_amount = v_services_total + v_parts_total,
        tax_amount = v_tax_amount,
        final_amount = v_final_amount
    WHERE order_id = p_order_id;
END //

-- Procedure: Update Part Stock After Service
CREATE PROCEDURE sp_update_part_stock_after_service(IN p_order_id INT)
BEGIN
    UPDATE PART p
    INNER JOIN SERVICE_ORDER_PART sop ON p.part_id = sop.part_id
    SET p.quantity_in_stock = p.quantity_in_stock - sop.quantity_used
    WHERE sop.order_id = p_order_id;
END //

-- Procedure: Generate Invoice Number
CREATE PROCEDURE sp_generate_invoice_number(OUT p_invoice_number VARCHAR(50))
BEGIN
    DECLARE v_year VARCHAR(4);
    DECLARE v_month VARCHAR(2);
    DECLARE v_sequence INT;

    SET v_year = YEAR(CURDATE());
    SET v_month = LPAD(MONTH(CURDATE()), 2, '0');

    SELECT COALESCE(MAX(CAST(SUBSTRING(invoice_number, -5) AS UNSIGNED)), 0) + 1
    INTO v_sequence
    FROM INVOICE
    WHERE invoice_number LIKE CONCAT('INV-', v_year, v_month, '%');

    SET p_invoice_number = CONCAT('INV-', v_year, v_month, '-', LPAD(v_sequence, 5, '0'));
END //

DELIMITER ;

-- ============================================================
-- Triggers
-- ============================================================

DELIMITER //

-- Trigger: Update Vehicle Mileage After Service
CREATE TRIGGER tr_update_vehicle_mileage
AFTER UPDATE ON SERVICE_ORDER
FOR EACH ROW
BEGIN
    IF NEW.status = 'completed' AND NEW.vehicle_mileage IS NOT NULL THEN
        UPDATE VEHICLE
        SET current_mileage = NEW.vehicle_mileage
        WHERE vehicle_id = NEW.vehicle_id
            AND (current_mileage IS NULL OR NEW.vehicle_mileage > current_mileage);
    END IF;
END //

-- Trigger: Create Service History After Order Completion
CREATE TRIGGER tr_create_service_history
AFTER UPDATE ON SERVICE_ORDER
FOR EACH ROW
BEGIN
    IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
        INSERT INTO VEHICLE_SERVICE_HISTORY (vehicle_id, order_id, service_date, service_description, mileage)
        SELECT
            NEW.vehicle_id,
            NEW.order_id,
            DATE(NEW.completion_time),
            GROUP_CONCAT(s.service_name SEPARATOR ', '),
            NEW.vehicle_mileage
        FROM SERVICE_ORDER_DETAIL sod
        JOIN SERVICE s ON sod.service_id = s.service_id
        WHERE sod.order_id = NEW.order_id;
    END IF;
END //

-- Trigger: Update Invoice Balance After Payment
CREATE TRIGGER tr_update_invoice_balance
AFTER INSERT ON PAYMENT
FOR EACH ROW
BEGIN
    UPDATE INVOICE
    SET amount_paid = amount_paid + NEW.amount,
        balance_due = total_amount - (amount_paid + NEW.amount),
        status = CASE
            WHEN (amount_paid + NEW.amount) >= total_amount THEN 'paid'
            WHEN (amount_paid + NEW.amount) > 0 THEN 'partially_paid'
            ELSE status
        END
    WHERE invoice_id = NEW.invoice_id;
END //

-- Trigger: Calculate Order Part Total Price
CREATE TRIGGER tr_calculate_part_total
BEFORE INSERT ON SERVICE_ORDER_PART
FOR EACH ROW
BEGIN
    SET NEW.total_price = NEW.quantity_used * NEW.unit_price;
END //

CREATE TRIGGER tr_calculate_part_total_update
BEFORE UPDATE ON SERVICE_ORDER_PART
FOR EACH ROW
BEGIN
    SET NEW.total_price = NEW.quantity_used * NEW.unit_price;
END //

DELIMITER ;

-- ============================================================
-- End of Schema
-- ============================================================
