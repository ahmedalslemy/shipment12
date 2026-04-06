# shipment12

A Flutter-based shipment management application built with Supabase as the backend.

## Project Description

Shipment12 is a comprehensive logistics and shipment management system that allows users to track shipments, manage warehouses, handle driver assignments, and process invoices. The application features role-based access control for different user types including administrators, drivers, warehouse staff, and customers.

Key features include:
- User authentication and role management
- Shipment tracking and status updates
- Warehouse inventory management
- Driver assignment and vehicle tracking
- Invoice generation and payment processing
- Real-time notifications
- Audit logging for compliance
- Map integration for location tracking

## Project Structure

```
lib/
├── models/           # Data models (User, Shipment, Warehouse, etc.)
├── screens/          # UI screens organized by user role
│   ├── admin/        # Admin-specific screens
│   ├── customer/     # Customer-specific screens
│   ├── driver/       # Driver-specific screens
│   └── staff/        # Warehouse staff screens
├── services/         # Backend services (Supabase integration)
│   ├── supabase_service.dart   # Supabase client initialization
│   ├── auth_service.dart       # Authentication logic
│   ├── user_service.dart       # User management
│   └── assignment_service.dart # Assignment handling
├── providers/        # State management providers
│   ├── auth_provider.dart      # Authentication state
│   └── user_provider.dart      # User data state
└── main.dart         # Application entry point
```

Supabase Structure:
- **users**: Stores user information with role-based access control
- **warehouses**: Warehouse inventory and capacity management
- **vehicles**: Fleet management with driver assignments
- **shipments**: Shipment tracking with origin/destination details
- **assignments**: Driver-shipment assignments
- **notifications**: User notifications and alerts
- **invoices**: Billing and payment processing
- **driver_earnings**: Driver compensation tracking
- **audit_logs**: System activity logging for compliance

## User Flow

1. **Authentication Flow**
   - User launches app → Login/Signup screen
   - Credentials validated via Supabase Auth + custom users table
   - Role-based redirection to appropriate dashboard

2. **Admin Flow**
   - Login → Admin Dashboard
   - Manage users, warehouses, vehicles, and system settings
   - View analytics and audit logs
   - Generate reports

3. **Driver Flow**
   - Login → Driver Dashboard
   - View assigned shipments
   - Update shipment status (pickup, in-transit, delivered)
   - View earnings and payment history
   - Navigate to delivery locations using integrated maps

4. **Staff Flow**
   - Login → Staff Dashboard
   - Manage warehouse inventory
   - Create and process new shipments
   - Assign shipments to drivers
   - Track warehouse capacity

5. **Customer Flow**
   - Login → Customer Dashboard
   - Create new shipments
   - Track existing shipments in real-time
   - View and pay invoices
   - Manage profile and payment methods

## SQL Schema

The application uses Supabase PostgreSQL with the following key tables:

### Core Tables
```sql
-- Users table with role-based access
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'customer',
    name TEXT,
    phone TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Warehouses for inventory management
CREATE TABLE warehouses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    address TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    current_occupancy INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Vehicles fleet management
CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID,
    license_plate TEXT NOT NULL,
    make TEXT NOT NULL,
    model TEXT NOT NULL,
    capacity INTEGER NOT NULL,
    current_location TEXT,
    status TEXT DEFAULT 'available',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Shipment tracking
CREATE TABLE shipments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID,
    driver_id UUID,
    origin_warehouse_id UUID,
    destination_address TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    pickup_date TIMESTAMP WITH TIME ZONE,
    delivery_date TIMESTAMP WITH TIME ZONE,
    item_description TEXT NOT NULL,
    weight REAL NOT NULL,
    volume REAL NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Assignment management
CREATE TABLE assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shipment_id UUID NOT NULL,
    driver_id UUID NOT NULL,
    assignment_date TIMESTAMP WITH TIME ZONE NOT NULL,
    status TEXT DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Financial tracking
CREATE TABLE invoices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID NOT NULL,
    shipment_id UUID,
    amount DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL,
    status TEXT DEFAULT 'pending',
    due_date TIMESTAMP WITH TIME ZONE,
    paid_at TIMESTAMP WITH TIME ZONE,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE driver_earnings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID NOT NULL,
    assignment_id UUID NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    bonus DECIMAL(10,2) DEFAULT 0,
    deductions DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL,
    status TEXT DEFAULT 'pending',
    payment_date TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Compliance and monitoring
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT DEFAULT 'info',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    action TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id UUID,
    details JSONB,
    ip_address TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### Key Functions
- `create_custom_user()`: Inserts new users into the users table
- `get_user_info()`: Retrieves user information by email
- `authenticate_user()`: Validates user credentials against the users table

### Sample Data
The system includes test data for:
- 2 drivers, 2 staff members, 2 customers, and 1 admin user
- 5 warehouses across different Spanish cities
- 6 vehicles with various statuses
- 6 shipments in different statuses (pending, in_transit, delivered)
- Corresponding assignments, notifications, invoices, and earnings records

## Technical Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL + Auth + Storage)
- **State Management**: Provider pattern
- **Authentication**: Supabase Auth with custom users table extension
- **Real-time Updates**: Supabase Realtime API
- **Mapping**: Integrated map components for location visualization

## Setup Instructions
1. Clone the repository
2. Configure Supabase credentials in `lib/services/supabase_service.dart`
3. Run database migrations from the `supabase/` directory
4. Install Flutter dependencies: `flutter pub get`
5. Run the application: `flutter run`