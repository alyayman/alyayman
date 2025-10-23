# Car Maintenance Center Database Design

This directory contains a complete database design for a Car Maintenance Center Management System.

## Files Included

1. **CAR_MAINTENANCE_ERD.md** - Comprehensive ERD documentation
   - Detailed entity descriptions
   - Complete attribute definitions
   - Relationship mappings
   - Business rules
   - Normalization notes

2. **car_maintenance_schema.sql** - Complete MySQL database schema
   - All table CREATE statements
   - Foreign key constraints
   - Indexes for performance
   - Sample data
   - Useful views
   - Stored procedures
   - Triggers for automation

3. **car_maintenance_erd_diagram.puml** - Visual ERD diagram (PlantUML format)
   - Can be rendered at http://www.plantuml.com/plantuml/
   - Shows all entities and relationships visually

## Database Overview

The database design includes **17 main entities**:

### Core Entities
- **CUSTOMER** - Customer information (individual & corporate)
- **VEHICLE** - Vehicle details and ownership
- **EMPLOYEE** - Staff members (mechanics, advisors, etc.)

### Service Management
- **SERVICE_CATEGORY** - Service categorization
- **SERVICE** - Individual service offerings
- **APPOINTMENT** - Scheduled appointments
- **SERVICE_ORDER** - Main service work orders
- **SERVICE_ORDER_DETAIL** - Detailed services performed
- **MAINTENANCE_REMINDER** - Automated service reminders

### Inventory Management
- **PART** - Parts inventory
- **SUPPLIER** - Parts suppliers
- **PURCHASE_ORDER** - Parts procurement
- **PURCHASE_ORDER_DETAIL** - Purchase order line items
- **SERVICE_ORDER_PART** - Parts used in services

### Billing
- **INVOICE** - Customer invoicing
- **PAYMENT** - Payment tracking

### History
- **VEHICLE_SERVICE_HISTORY** - Service history records

## How to Use

### 1. Create the Database

```bash
# Login to MySQL
mysql -u root -p

# Create database
CREATE DATABASE car_maintenance_center;
USE car_maintenance_center;

# Import schema
source car_maintenance_schema.sql;
```

### 2. View the ERD Diagram

**Option 1: Online PlantUML Viewer**
1. Go to http://www.plantuml.com/plantuml/
2. Copy the contents of `car_maintenance_erd_diagram.puml`
3. Paste and view the rendered diagram

**Option 2: VS Code Extension**
1. Install "PlantUML" extension in VS Code
2. Open `car_maintenance_erd_diagram.puml`
3. Press `Alt+D` to preview

**Option 3: Command Line**
```bash
# Install PlantUML
sudo apt-get install plantuml

# Generate diagram
plantuml car_maintenance_erd_diagram.puml
```

### 3. Sample Queries

The schema includes sample data. Try these queries:

```sql
-- View today's appointments
SELECT * FROM v_todays_appointments;

-- Check outstanding invoices
SELECT * FROM v_outstanding_invoices;

-- Find low stock parts
SELECT * FROM v_low_stock_parts;

-- View vehicle service history
SELECT * FROM v_vehicle_service_summary;

-- Check mechanic performance
SELECT * FROM v_mechanic_performance;
```

## Key Features

### Business Logic
✅ Walk-in customers supported (appointments optional)
✅ Multiple payment methods and partial payments
✅ Automatic inventory tracking
✅ Service warranty management
✅ Maintenance reminder system
✅ Customer loyalty tracking
✅ Corporate fleet management

### Data Integrity
✅ Foreign key constraints
✅ Check constraints for data validation
✅ Unique constraints on critical fields
✅ Cascading deletes where appropriate

### Performance
✅ Strategic indexes on frequently queried columns
✅ Optimized views for common reports
✅ Efficient query patterns

### Automation
✅ Triggers for automatic calculations
✅ Auto-update vehicle mileage
✅ Automatic invoice balance updates
✅ Service history creation

## Customization

### Adding New Service Types
```sql
INSERT INTO SERVICE_CATEGORY (category_name, description)
VALUES ('Your Category', 'Description');

INSERT INTO SERVICE (category_id, service_name, base_price, estimated_duration_minutes)
VALUES (category_id, 'Service Name', 99.99, 60);
```

### Adding New Parts
```sql
INSERT INTO PART (part_number, part_name, unit_cost, unit_price, quantity_in_stock, minimum_stock_level, supplier_id)
VALUES ('PART-001', 'Part Name', 10.00, 25.00, 50, 10, supplier_id);
```

### Adjusting Tax Rates
Edit the stored procedure `sp_calculate_order_total`:
```sql
SET v_tax_rate = 8.5; -- Change to your tax rate
```

## Database Statistics

- **17 Tables** - Fully normalized to 3NF
- **5 Views** - For common reporting needs
- **3 Stored Procedures** - Business logic automation
- **5 Triggers** - Automatic data management
- **30+ Indexes** - Performance optimization
- **100+ Attributes** - Comprehensive data model

## Relationships Summary

- **1:N Relationships**: 21 (e.g., Customer → Vehicle)
- **1:1 Relationships**: 2 (e.g., Service_Order → Invoice)
- **M:N Relationships**: 3 (resolved with junction tables)

## Scalability Considerations

This design supports:
- ✅ Multiple locations (extend with LOCATION table)
- ✅ High transaction volume (indexed appropriately)
- ✅ Historical data retention (partitioning ready)
- ✅ Reporting and analytics (denormalized views)
- ✅ API integration (clean schema design)

## Future Enhancements

Consider adding these entities for advanced features:
1. **PROMOTION** - Discount campaigns
2. **WARRANTY_CLAIM** - Warranty tracking
3. **CUSTOMER_FEEDBACK** - Reviews and ratings
4. **NOTIFICATION_LOG** - Communication tracking
5. **AUDIT_LOG** - Change tracking
6. **EMPLOYEE_SCHEDULE** - Staff scheduling
7. **BAY_MANAGEMENT** - Workshop bay allocation
8. **LOYALTY_PROGRAM** - Customer rewards

## Technical Requirements

- **MySQL**: 5.7+ or MariaDB 10.2+
- **Storage Engine**: InnoDB (for transaction support)
- **Charset**: UTF8MB4 (full Unicode support)
- **Collation**: utf8mb4_unicode_ci

## Support & Documentation

For detailed entity descriptions, attribute definitions, and business rules, refer to **CAR_MAINTENANCE_ERD.md**.

## License

This database design is provided as-is for educational and commercial use.

---

**Created**: 2025-10-23
**Version**: 1.0
**Database Type**: MySQL/MariaDB
**Normalization Level**: 3NF
