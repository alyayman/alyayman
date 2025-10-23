# Car Maintenance Center - Entity Relationship Diagram (ERD)

## Overview
This document describes the complete database design for a Car Maintenance Center Management System. The system handles customer management, vehicle tracking, service scheduling, inventory management, and billing.

---

## Entities and Attributes

### 1. CUSTOMER
Stores information about customers who own vehicles.

**Attributes:**
- `customer_id` (PK) - INT, Auto-increment, Unique identifier
- `first_name` - VARCHAR(50), NOT NULL
- `last_name` - VARCHAR(50), NOT NULL
- `email` - VARCHAR(100), UNIQUE, NOT NULL
- `phone_primary` - VARCHAR(20), NOT NULL
- `phone_secondary` - VARCHAR(20), NULL
- `address_street` - VARCHAR(200)
- `address_city` - VARCHAR(100)
- `address_state` - VARCHAR(50)
- `address_zip` - VARCHAR(10)
- `date_registered` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `customer_type` - ENUM('individual', 'corporate'), DEFAULT 'individual'
- `notes` - TEXT, NULL
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 2. VEHICLE
Stores information about vehicles owned by customers.

**Attributes:**
- `vehicle_id` (PK) - INT, Auto-increment
- `customer_id` (FK) - INT, References CUSTOMER
- `vin` - VARCHAR(17), UNIQUE, NOT NULL (Vehicle Identification Number)
- `license_plate` - VARCHAR(20), UNIQUE, NOT NULL
- `make` - VARCHAR(50), NOT NULL (e.g., Toyota, Ford)
- `model` - VARCHAR(50), NOT NULL
- `year` - INT, NOT NULL
- `color` - VARCHAR(30)
- `engine_type` - VARCHAR(50) (e.g., V6, I4, Electric)
- `transmission_type` - ENUM('automatic', 'manual', 'cvt')
- `mileage_at_registration` - INT
- `current_mileage` - INT
- `date_registered` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `notes` - TEXT
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 3. EMPLOYEE
Stores information about maintenance center staff.

**Attributes:**
- `employee_id` (PK) - INT, Auto-increment
- `first_name` - VARCHAR(50), NOT NULL
- `last_name` - VARCHAR(50), NOT NULL
- `email` - VARCHAR(100), UNIQUE
- `phone` - VARCHAR(20), NOT NULL
- `role` - ENUM('mechanic', 'service_advisor', 'manager', 'cashier', 'admin'), NOT NULL
- `specialty` - VARCHAR(100) (e.g., 'Engine Specialist', 'Electrical Systems')
- `hire_date` - DATE, NOT NULL
- `hourly_rate` - DECIMAL(10,2)
- `is_active` - BOOLEAN, DEFAULT TRUE
- `certifications` - TEXT (JSON or comma-separated certifications)

---

### 4. SERVICE_CATEGORY
Defines categories of services offered.

**Attributes:**
- `category_id` (PK) - INT, Auto-increment
- `category_name` - VARCHAR(100), UNIQUE, NOT NULL (e.g., 'Oil Change', 'Brake Service')
- `description` - TEXT
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 5. SERVICE
Defines specific services offered by the maintenance center.

**Attributes:**
- `service_id` (PK) - INT, Auto-increment
- `category_id` (FK) - INT, References SERVICE_CATEGORY
- `service_name` - VARCHAR(100), NOT NULL
- `description` - TEXT
- `estimated_duration_minutes` - INT (estimated time to complete)
- `base_price` - DECIMAL(10,2), NOT NULL
- `requires_parts` - BOOLEAN, DEFAULT FALSE
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 6. APPOINTMENT
Stores scheduled appointments for vehicle services.

**Attributes:**
- `appointment_id` (PK) - INT, Auto-increment
- `vehicle_id` (FK) - INT, References VEHICLE
- `customer_id` (FK) - INT, References CUSTOMER
- `service_advisor_id` (FK) - INT, References EMPLOYEE (who handles the appointment)
- `appointment_date` - DATE, NOT NULL
- `appointment_time` - TIME, NOT NULL
- `status` - ENUM('scheduled', 'confirmed', 'in_progress', 'completed', 'cancelled', 'no_show'), DEFAULT 'scheduled'
- `estimated_duration_minutes` - INT
- `notes` - TEXT
- `created_at` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `updated_at` - DATETIME, ON UPDATE CURRENT_TIMESTAMP

---

### 7. SERVICE_ORDER
Main entity for tracking service work performed on vehicles.

**Attributes:**
- `order_id` (PK) - INT, Auto-increment
- `appointment_id` (FK) - INT, References APPOINTMENT (nullable for walk-ins)
- `vehicle_id` (FK) - INT, References VEHICLE
- `customer_id` (FK) - INT, References CUSTOMER
- `service_advisor_id` (FK) - INT, References EMPLOYEE
- `order_date` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `start_time` - DATETIME
- `completion_time` - DATETIME
- `vehicle_mileage` - INT (mileage at time of service)
- `status` - ENUM('pending', 'in_progress', 'completed', 'on_hold', 'cancelled'), DEFAULT 'pending'
- `priority` - ENUM('low', 'normal', 'high', 'urgent'), DEFAULT 'normal'
- `total_amount` - DECIMAL(10,2)
- `discount_amount` - DECIMAL(10,2), DEFAULT 0
- `tax_amount` - DECIMAL(10,2)
- `final_amount` - DECIMAL(10,2)
- `notes` - TEXT
- `warranty_expiry_date` - DATE (warranty end date for this service)

---

### 8. SERVICE_ORDER_DETAIL
Links specific services to service orders (many-to-many relationship).

**Attributes:**
- `order_detail_id` (PK) - INT, Auto-increment
- `order_id` (FK) - INT, References SERVICE_ORDER
- `service_id` (FK) - INT, References SERVICE
- `assigned_mechanic_id` (FK) - INT, References EMPLOYEE
- `quantity` - INT, DEFAULT 1
- `service_price` - DECIMAL(10,2), NOT NULL (actual price charged)
- `discount_amount` - DECIMAL(10,2), DEFAULT 0
- `start_time` - DATETIME
- `completion_time` - DATETIME
- `status` - ENUM('pending', 'in_progress', 'completed', 'on_hold'), DEFAULT 'pending'
- `notes` - TEXT
- `labor_hours` - DECIMAL(5,2)

---

### 9. PART
Stores information about parts/inventory available.

**Attributes:**
- `part_id` (PK) - INT, Auto-increment
- `part_number` - VARCHAR(50), UNIQUE, NOT NULL (manufacturer part number)
- `part_name` - VARCHAR(100), NOT NULL
- `description` - TEXT
- `category` - VARCHAR(50) (e.g., 'Oil Filter', 'Brake Pad', 'Battery')
- `manufacturer` - VARCHAR(100)
- `unit_cost` - DECIMAL(10,2), NOT NULL (cost to the center)
- `unit_price` - DECIMAL(10,2), NOT NULL (selling price)
- `quantity_in_stock` - INT, DEFAULT 0
- `minimum_stock_level` - INT, DEFAULT 0 (reorder threshold)
- `location_shelf` - VARCHAR(50) (physical location in warehouse)
- `supplier_id` (FK) - INT, References SUPPLIER
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 10. SERVICE_ORDER_PART
Links parts used in service orders (many-to-many relationship).

**Attributes:**
- `order_part_id` (PK) - INT, Auto-increment
- `order_id` (FK) - INT, References SERVICE_ORDER
- `order_detail_id` (FK) - INT, References SERVICE_ORDER_DETAIL (which specific service used this part)
- `part_id` (FK) - INT, References PART
- `quantity_used` - INT, NOT NULL
- `unit_price` - DECIMAL(10,2), NOT NULL (price charged to customer)
- `total_price` - DECIMAL(10,2), NOT NULL (quantity * unit_price)
- `notes` - TEXT

---

### 11. SUPPLIER
Stores information about parts suppliers.

**Attributes:**
- `supplier_id` (PK) - INT, Auto-increment
- `supplier_name` - VARCHAR(100), NOT NULL
- `contact_person` - VARCHAR(100)
- `email` - VARCHAR(100)
- `phone` - VARCHAR(20)
- `address_street` - VARCHAR(200)
- `address_city` - VARCHAR(100)
- `address_state` - VARCHAR(50)
- `address_zip` - VARCHAR(10)
- `payment_terms` - VARCHAR(100) (e.g., 'Net 30', 'COD')
- `is_active` - BOOLEAN, DEFAULT TRUE

---

### 12. PURCHASE_ORDER
Tracks orders placed to suppliers for parts.

**Attributes:**
- `purchase_order_id` (PK) - INT, Auto-increment
- `supplier_id` (FK) - INT, References SUPPLIER
- `order_date` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `expected_delivery_date` - DATE
- `actual_delivery_date` - DATE
- `status` - ENUM('pending', 'ordered', 'partially_received', 'received', 'cancelled'), DEFAULT 'pending'
- `total_amount` - DECIMAL(10,2)
- `notes` - TEXT
- `created_by` (FK) - INT, References EMPLOYEE

---

### 13. PURCHASE_ORDER_DETAIL
Details of parts in a purchase order.

**Attributes:**
- `po_detail_id` (PK) - INT, Auto-increment
- `purchase_order_id` (FK) - INT, References PURCHASE_ORDER
- `part_id` (FK) - INT, References PART
- `quantity_ordered` - INT, NOT NULL
- `quantity_received` - INT, DEFAULT 0
- `unit_cost` - DECIMAL(10,2), NOT NULL
- `total_cost` - DECIMAL(10,2), NOT NULL

---

### 14. INVOICE
Stores billing information for service orders.

**Attributes:**
- `invoice_id` (PK) - INT, Auto-increment
- `order_id` (FK) - INT, References SERVICE_ORDER
- `invoice_number` - VARCHAR(50), UNIQUE, NOT NULL
- `invoice_date` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `due_date` - DATE
- `subtotal` - DECIMAL(10,2), NOT NULL
- `discount_amount` - DECIMAL(10,2), DEFAULT 0
- `tax_rate` - DECIMAL(5,2) (percentage)
- `tax_amount` - DECIMAL(10,2)
- `total_amount` - DECIMAL(10,2), NOT NULL
- `amount_paid` - DECIMAL(10,2), DEFAULT 0
- `balance_due` - DECIMAL(10,2)
- `status` - ENUM('draft', 'sent', 'paid', 'partially_paid', 'overdue', 'cancelled'), DEFAULT 'draft'
- `notes` - TEXT

---

### 15. PAYMENT
Tracks payments made by customers.

**Attributes:**
- `payment_id` (PK) - INT, Auto-increment
- `invoice_id` (FK) - INT, References INVOICE
- `payment_date` - DATETIME, DEFAULT CURRENT_TIMESTAMP
- `payment_method` - ENUM('cash', 'credit_card', 'debit_card', 'check', 'bank_transfer', 'other'), NOT NULL
- `amount` - DECIMAL(10,2), NOT NULL
- `reference_number` - VARCHAR(100) (check number, transaction ID, etc.)
- `processed_by` (FK) - INT, References EMPLOYEE
- `notes` - TEXT

---

### 16. VEHICLE_SERVICE_HISTORY
Denormalized view/table for quick access to service history (could be a view).

**Attributes:**
- `history_id` (PK) - INT, Auto-increment
- `vehicle_id` (FK) - INT, References VEHICLE
- `order_id` (FK) - INT, References SERVICE_ORDER
- `service_date` - DATE
- `service_description` - TEXT
- `mileage` - INT
- `next_service_due_date` - DATE (calculated based on service type)
- `next_service_due_mileage` - INT

---

### 17. MAINTENANCE_REMINDER
Stores upcoming maintenance reminders for vehicles.

**Attributes:**
- `reminder_id` (PK) - INT, Auto-increment
- `vehicle_id` (FK) - INT, References VEHICLE
- `service_id` (FK) - INT, References SERVICE
- `last_service_date` - DATE
- `last_service_mileage` - INT
- `next_due_date` - DATE
- `next_due_mileage` - INT
- `reminder_sent` - BOOLEAN, DEFAULT FALSE
- `reminder_sent_date` - DATETIME
- `status` - ENUM('active', 'completed', 'cancelled'), DEFAULT 'active'

---

## Relationships

### One-to-Many Relationships

1. **CUSTOMER → VEHICLE** (1:N)
   - One customer can own multiple vehicles
   - FK: `vehicle.customer_id` → `customer.customer_id`

2. **CUSTOMER → APPOINTMENT** (1:N)
   - One customer can have multiple appointments
   - FK: `appointment.customer_id` → `customer.customer_id`

3. **CUSTOMER → SERVICE_ORDER** (1:N)
   - One customer can have multiple service orders
   - FK: `service_order.customer_id` → `customer.customer_id`

4. **VEHICLE → APPOINTMENT** (1:N)
   - One vehicle can have multiple appointments
   - FK: `appointment.vehicle_id` → `vehicle.vehicle_id`

5. **VEHICLE → SERVICE_ORDER** (1:N)
   - One vehicle can have multiple service orders
   - FK: `service_order.vehicle_id` → `vehicle.vehicle_id`

6. **VEHICLE → VEHICLE_SERVICE_HISTORY** (1:N)
   - One vehicle has multiple service history records
   - FK: `vehicle_service_history.vehicle_id` → `vehicle.vehicle_id`

7. **VEHICLE → MAINTENANCE_REMINDER** (1:N)
   - One vehicle can have multiple maintenance reminders
   - FK: `maintenance_reminder.vehicle_id` → `vehicle.vehicle_id`

8. **EMPLOYEE → APPOINTMENT** (1:N)
   - One service advisor can handle multiple appointments
   - FK: `appointment.service_advisor_id` → `employee.employee_id`

9. **EMPLOYEE → SERVICE_ORDER** (1:N)
   - One service advisor can create multiple service orders
   - FK: `service_order.service_advisor_id` → `employee.employee_id`

10. **EMPLOYEE → SERVICE_ORDER_DETAIL** (1:N)
    - One mechanic can be assigned to multiple service order details
    - FK: `service_order_detail.assigned_mechanic_id` → `employee.employee_id`

11. **SERVICE_CATEGORY → SERVICE** (1:N)
    - One category contains multiple services
    - FK: `service.category_id` → `service_category.category_id`

12. **SERVICE → SERVICE_ORDER_DETAIL** (1:N)
    - One service can appear in multiple order details
    - FK: `service_order_detail.service_id` → `service.service_id`

13. **SERVICE_ORDER → SERVICE_ORDER_DETAIL** (1:N)
    - One service order can have multiple service details
    - FK: `service_order_detail.order_id` → `service_order.order_id`

14. **SERVICE_ORDER → SERVICE_ORDER_PART** (1:N)
    - One service order can use multiple parts
    - FK: `service_order_part.order_id` → `service_order.order_id`

15. **SERVICE_ORDER → INVOICE** (1:1 or 1:N)
    - One service order generates one invoice (typically)
    - FK: `invoice.order_id` → `service_order.order_id`

16. **SUPPLIER → PART** (1:N)
    - One supplier provides multiple parts
    - FK: `part.supplier_id` → `supplier.supplier_id`

17. **SUPPLIER → PURCHASE_ORDER** (1:N)
    - One supplier can receive multiple purchase orders
    - FK: `purchase_order.supplier_id` → `supplier.supplier_id`

18. **PURCHASE_ORDER → PURCHASE_ORDER_DETAIL** (1:N)
    - One purchase order contains multiple part details
    - FK: `purchase_order_detail.purchase_order_id` → `purchase_order.purchase_order_id`

19. **PART → PURCHASE_ORDER_DETAIL** (1:N)
    - One part can be ordered in multiple purchase orders
    - FK: `purchase_order_detail.part_id` → `part.part_id`

20. **PART → SERVICE_ORDER_PART** (1:N)
    - One part can be used in multiple service orders
    - FK: `service_order_part.part_id` → `part.part_id`

21. **INVOICE → PAYMENT** (1:N)
    - One invoice can have multiple payments
    - FK: `payment.invoice_id` → `invoice.invoice_id`

22. **APPOINTMENT → SERVICE_ORDER** (1:1)
    - One appointment can result in one service order
    - FK: `service_order.appointment_id` → `appointment.appointment_id`

---

## ERD Visual Representation

```
┌─────────────┐
│  CUSTOMER   │
├─────────────┤
│ PK customer_id
│    first_name
│    last_name
│    email
│    phone_primary
│    ...
└──────┬──────┘
       │ 1
       │
       │ N
┌──────┴──────┐
│   VEHICLE   │
├─────────────┤
│ PK vehicle_id
│ FK customer_id
│    vin
│    license_plate
│    make
│    model
│    year
│    ...
└──────┬──────┘
       │ 1
       ├────────────────┐
       │ N              │ N
┌──────┴──────┐  ┌─────┴────────┐
│ APPOINTMENT │  │SERVICE_ORDER │
├─────────────┤  ├──────────────┤
│ PK appointment_id │ PK order_id
│ FK vehicle_id  │ FK appointment_id
│ FK customer_id │ FK vehicle_id
│ FK service_advisor_id │ FK customer_id
│    ...        │ FK service_advisor_id
└──────┬────────┘  │    ...
       │ 1         └──────┬───────┘
       │                  │ 1
       │                  │
                          │ N
                   ┌──────┴────────────┐
                   │SERVICE_ORDER_DETAIL│
                   ├───────────────────┤
                   │ PK order_detail_id
                   │ FK order_id
                   │ FK service_id
                   │ FK assigned_mechanic_id
                   │    ...
                   └──────┬────────────┘
                          │ N
                          │
                          │ 1
                   ┌──────┴────────┐
                   │    SERVICE    │
                   ├───────────────┤
                   │ PK service_id
                   │ FK category_id
                   │    service_name
                   │    base_price
                   │    ...
                   └──────┬────────┘
                          │ N
                          │
                          │ 1
                   ┌──────┴──────────────┐
                   │  SERVICE_CATEGORY   │
                   ├─────────────────────┤
                   │ PK category_id
                   │    category_name
                   │    ...
                   └─────────────────────┘

┌─────────────┐         ┌──────────────────┐
│  EMPLOYEE   │ 1───N   │SERVICE_ORDER_DETAIL│
├─────────────┤         └──────────────────┘
│ PK employee_id
│    first_name
│    last_name
│    role
│    specialty
│    ...
└─────────────┘

┌─────────────┐
│SERVICE_ORDER│ 1
├─────────────┤ │
│ PK order_id │ │
│    ...      │ │
└──────┬──────┘ │
       │ 1      │ N
       │   ┌────┴────────────┐
       │   │SERVICE_ORDER_PART│
       │   ├─────────────────┤
       │   │ PK order_part_id
       │   │ FK order_id
       │   │ FK part_id
       │   │ FK order_detail_id
       │   │    quantity_used
       │   │    ...
       │   └────┬────────────┘
       │        │ N
       │        │
       │        │ 1
       │   ┌────┴────────┐
       │   │    PART     │
       │   ├─────────────┤
       │   │ PK part_id
       │   │ FK supplier_id
       │   │    part_number
       │   │    part_name
       │   │    ...
       │   └────┬────────┘
       │        │ N
       │        │
       │        │ 1
       │   ┌────┴────────┐
       │   │  SUPPLIER   │
       │   ├─────────────┤
       │   │ PK supplier_id
       │   │    supplier_name
       │   │    ...
       │   └────┬────────┘
       │        │ 1
       │        │
       │        │ N
       │   ┌────┴───────────┐
       │   │ PURCHASE_ORDER │
       │   ├────────────────┤
       │   │ PK purchase_order_id
       │   │ FK supplier_id
       │   │    order_date
       │   │    ...
       │   └────┬───────────┘
       │        │ 1
       │        │
       │        │ N
       │   ┌────┴────────────────┐
       │   │PURCHASE_ORDER_DETAIL│
       │   ├─────────────────────┤
       │   │ PK po_detail_id
       │   │ FK purchase_order_id
       │   │ FK part_id
       │   │    ...
       │   └─────────────────────┘
       │
       │ 1
┌──────┴──────┐
│   INVOICE   │
├─────────────┤
│ PK invoice_id
│ FK order_id
│    invoice_number
│    total_amount
│    ...
└──────┬──────┘
       │ 1
       │
       │ N
┌──────┴──────┐
│   PAYMENT   │
├─────────────┤
│ PK payment_id
│ FK invoice_id
│    payment_date
│    amount
│    ...
└─────────────┘
```

---

## Key Business Rules

1. **Customer-Vehicle**: A customer must exist before a vehicle can be registered
2. **Appointment-Service Order**: An appointment is optional; walk-in customers can have service orders without appointments
3. **Service Order Status Flow**: pending → in_progress → completed (or cancelled)
4. **Invoice Generation**: An invoice is generated only when a service order is completed
5. **Payment Processing**: Multiple partial payments can be made against a single invoice
6. **Parts Management**: Parts quantity is decremented when used in a service order
7. **Inventory Reorder**: When part quantity falls below minimum_stock_level, generate purchase order
8. **Employee Roles**:
   - Service advisors handle appointments and create service orders
   - Mechanics perform the actual service work
   - Cashiers process payments
9. **Maintenance Reminders**: Automatically generated based on service intervals (time or mileage)
10. **Warranty Tracking**: Each service order has a warranty expiry date

---

## Indexes for Performance

Recommended indexes for optimal query performance:

```sql
-- Customer indexes
CREATE INDEX idx_customer_email ON CUSTOMER(email);
CREATE INDEX idx_customer_phone ON CUSTOMER(phone_primary);
CREATE INDEX idx_customer_name ON CUSTOMER(last_name, first_name);

-- Vehicle indexes
CREATE INDEX idx_vehicle_customer ON VEHICLE(customer_id);
CREATE INDEX idx_vehicle_vin ON VEHICLE(vin);
CREATE INDEX idx_vehicle_plate ON VEHICLE(license_plate);

-- Appointment indexes
CREATE INDEX idx_appointment_date ON APPOINTMENT(appointment_date, appointment_time);
CREATE INDEX idx_appointment_vehicle ON APPOINTMENT(vehicle_id);
CREATE INDEX idx_appointment_status ON APPOINTMENT(status);

-- Service Order indexes
CREATE INDEX idx_order_date ON SERVICE_ORDER(order_date);
CREATE INDEX idx_order_vehicle ON SERVICE_ORDER(vehicle_id);
CREATE INDEX idx_order_customer ON SERVICE_ORDER(customer_id);
CREATE INDEX idx_order_status ON SERVICE_ORDER(status);

-- Invoice indexes
CREATE INDEX idx_invoice_number ON INVOICE(invoice_number);
CREATE INDEX idx_invoice_date ON INVOICE(invoice_date);
CREATE INDEX idx_invoice_status ON INVOICE(status);

-- Payment indexes
CREATE INDEX idx_payment_invoice ON PAYMENT(invoice_id);
CREATE INDEX idx_payment_date ON PAYMENT(payment_date);

-- Part indexes
CREATE INDEX idx_part_number ON PART(part_number);
CREATE INDEX idx_part_name ON PART(part_name);
CREATE INDEX idx_part_stock ON PART(quantity_in_stock);
```

---

## Database Constraints

1. **Primary Keys**: All tables have auto-incrementing integer primary keys
2. **Foreign Keys**: All foreign keys have ON DELETE and ON UPDATE rules:
   - Most use RESTRICT to prevent accidental deletion
   - Some use CASCADE where appropriate (e.g., order details)
3. **Unique Constraints**:
   - Customer email
   - Vehicle VIN and license plate
   - Employee email
   - Part number
   - Invoice number
4. **Check Constraints**:
   - Prices and amounts >= 0
   - Quantities >= 0
   - Year between 1900 and current year + 1
   - Phone numbers follow format validation
   - Email addresses follow format validation

---

## Normalization

This ERD follows **Third Normal Form (3NF)**:
- **1NF**: All attributes contain atomic values
- **2NF**: No partial dependencies on composite keys
- **3NF**: No transitive dependencies

The design can be extended to include:
- **BCNF** for specific business requirements
- **Denormalization** for reporting tables (like VEHICLE_SERVICE_HISTORY)

---

## Future Enhancements

Potential additions to the ERD:

1. **PROMOTION/DISCOUNT**: Manage promotional offers and discount codes
2. **WARRANTY_CLAIM**: Track warranty claims and coverage
3. **CUSTOMER_FEEDBACK**: Store customer reviews and ratings
4. **NOTIFICATION**: Track all communications sent to customers
5. **AUDIT_LOG**: Track all changes to critical data
6. **EMPLOYEE_SCHEDULE**: Manage employee work schedules and availability
7. **BAY/WORKSTATION**: Manage service bays and equipment
8. **VENDOR_QUOTE**: Track quotes from multiple suppliers before ordering
9. **RETURN_PART**: Handle part returns to suppliers
10. **LOYALTY_PROGRAM**: Customer loyalty points and rewards
