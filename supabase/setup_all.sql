-- Create all tables for Shipment Application

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'customer',
  name TEXT,
  phone TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Warehouses table
CREATE TABLE IF NOT EXISTS warehouses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  capacity INTEGER NOT NULL,
  current_occupancy INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Vehicles table
CREATE TABLE IF NOT EXISTS vehicles (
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

-- Shipments table
CREATE TABLE IF NOT EXISTS shipments (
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

-- Assignments table
CREATE TABLE IF NOT EXISTS assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  shipment_id UUID NOT NULL,
  driver_id UUID NOT NULL,
  assignment_date TIMESTAMP WITH TIME ZONE NOT NULL,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT DEFAULT 'info',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Invoices table
CREATE TABLE IF NOT EXISTS invoices (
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

-- Driver earnings table
CREATE TABLE IF NOT EXISTS driver_earnings (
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

-- Audit logs table
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  details JSONB,
  ip_address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert test users
INSERT INTO users (id, email, password, role, name, phone, created_at) VALUES
('a1111111-1111-1111-1111-111111111111', 'driver1@shipment.app', 'driver123', 'driver', 'John Driver', '+1-555-1001', NOW()),
('a2222222-2222-2222-2222-222222222222', 'driver2@shipment.app', 'driver123', 'driver', 'Jane Driver', '+1-555-1002', NOW()),
('a3333333-3333-3333-3333-333333333333', 'staff1@shipment.app', 'staff123', 'staff', 'Bob Staff', '+1-555-2001', NOW()),
('a4444444-4444-4444-4444-444444444444', 'staff2@shipment.app', 'staff123', 'staff', 'Alice Staff', '+1-555-2002', NOW()),
('a5555555-5555-5555-5555-555555555555', 'customer1@shipment.app', 'customer123', 'customer', 'Mike Customer', '+1-555-3001', NOW()),
('a6666666-6666-6666-6666-666666666666', 'customer2@shipment.app', 'customer123', 'customer', 'Sarah Customer', '+1-555-3002', NOW()),
('a7777777-7777-7777-7777-777777777777', 'admin2@shipment.app', 'admin123', 'admin', 'Super Admin', '+1-555-0001', NOW())
ON CONFLICT (id) DO NOTHING;

-- Insert test warehouses
INSERT INTO warehouses (id, name, address, capacity, current_occupancy, created_at) VALUES
('10e2f211-bc7d-419b-bd52-8adfaad1d4ff', 'Main Warehouse', '123 Main St, City, ST 12345', 10000, 4500, NOW()),
('d8e131d2-bca9-4d8a-91e5-5101913b42c3', 'East Distribution', '456 East Ave, Town, TT 23456', 8000, 3200, NOW()),
('29b34849-b215-4115-89b5-9d2e5132c1be', 'West Hub', '789 West Blvd, City, CT 34567', 12000, 6800, NOW()),
('c4444444-4444-4444-4444-444444444444', 'Southern Distribution', '111 South Road, Sunny Town, ST 40111', 12000, 6500, NOW()),
('c5555555-5555-5555-5555-555555555555', 'Northern Hub', '222 North Ave, Cold City, CC 50112', 9000, 4200, NOW())
ON CONFLICT (id) DO NOTHING;

-- Insert test vehicles
INSERT INTO vehicles (id, driver_id, license_plate, make, model, capacity, current_location, status, created_at) VALUES
('56dbf338-5792-45a5-93fe-f91369edad59', 'a1111111-1111-1111-1111-111111111111', 'ABC-1234', 'Ford', 'Transit', 3000, '40.7128,-74.0060', 'en_route', NOW()),
('3236f7b0-9088-404b-8b4d-8587a004c633', 'a2222222-2222-2222-2222-222222222222', 'DEF-5678', 'Mercedes', 'Sprinter', 3500, '34.0522,-118.2437', 'en_route', NOW()),
('d4444444-4444-4444-4444-444444444444', NULL, 'GHI-3456', 'RAM', 'ProMaster', 3200, '41.8781,-87.6298', 'available', NOW()),
('d5555555-5555-5555-5555-555555555555', NULL, 'JKL-7890', 'Ford', 'E-Transit', 2800, '39.7392,-104.9903', 'available', NOW()),
('d6666666-6666-6666-6666-666666666666', NULL, 'MNO-1122', 'Chevrolet', 'Silverado', 2500, '33.4484,-112.0740', 'maintenance', NOW())
ON CONFLICT (id) DO NOTHING;

-- Insert test shipments
INSERT INTO shipments (id, customer_id, driver_id, origin_warehouse_id, destination_address, status, pickup_date, delivery_date, item_description, weight, volume, created_at) VALUES
('75bb215b-e2e9-49b5-8b1d-430001e32d16', 'a5555555-5555-5555-5555-555555555555', 'a1111111-1111-1111-1111-111111111111', '10e2f211-bc7d-419b-bd52-8adfaad1d4ff', '123 Customer St, New York, NY 10001', 'in_transit', NOW() - INTERVAL '1 day', NOW() + INTERVAL '2 days', 'Electronics Package', 25.50, 2.50, NOW() - INTERVAL '3 days'),
('ada7c768-af85-4333-b1c6-58ab4f8677c7', 'a6666666-6666-6666-6666-666666666666', 'a2222222-2222-2222-2222-222222222222', 'd8e131d2-bca9-4d8a-91e5-5101913b42c3', '456 Business Ave, Los Angeles, CA 90001', 'delivered', NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 days', 'Office Furniture', 150.00, 12.00, NOW() - INTERVAL '7 days'),
('0b7a1535-27f2-4351-8462-7d901f1cc095', 'a5555555-5555-5555-5555-555555555555', NULL, '29b34849-b215-4115-89b5-9d2e5132c1be', '789 Residential Rd, Chicago, IL 60601', 'pending', NOW() + INTERVAL '1 day', NOW() + INTERVAL '3 days', 'Home Appliances', 75.00, 5.50, NOW() - INTERVAL '2 days'),
('e4444444-4444-4444-4444-444444444444', 'a5555555-5555-5555-5555-555555555555', NULL, 'c4444444-4444-4444-4444-444444444444', '555 New Home St, Suburbia, SU 60113', 'pending', NOW() + INTERVAL '2 days', NOW() + INTERVAL '4 days', 'Furniture Set', 180.00, 15.50, NOW()),
('e5555555-5555-5555-5555-555555555555', 'a6666666-6666-6666-6666-666666666666', 'a2222222-2222-2222-2222-222222222222', 'c5555555-5555-5555-5555-555555555555', '666 Office Park, Business District, BD 70114', 'in_transit', NOW() - INTERVAL '1 day', NOW() + INTERVAL '1 day', 'Office Equipment', 75.50, 6.20, NOW()),
('e6666666-6666-6666-6666-666666666666', 'a5555555-5555-5555-5555-555555555555', 'a1111111-1111-1111-1111-111111111111', '10e2f211-bc7d-419b-bd52-8adfaad1d4ff', '777 Factory Way, Industrial Park, IP 80115', 'delivered', NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 days', 'Manufacturing Parts', 500.00, 25.00, NOW())
ON CONFLICT (id) DO NOTHING;

-- Insert test assignments
INSERT INTO assignments (id, shipment_id, driver_id, assignment_date, status, created_at) VALUES
('b1111111-1111-1111-1111-111111111111', '75bb215b-e2e9-49b5-8b1d-430001e32d16', 'a1111111-1111-1111-1111-111111111111', NOW() - INTERVAL '1 day', 'accepted', NOW() - INTERVAL '1 day'),
('b2222222-2222-2222-2222-222222222222', 'ada7c768-af85-4333-b1c6-58ab4f8677c7', 'a2222222-2222-2222-2222-222222222222', NOW() - INTERVAL '3 days', 'completed', NOW() - INTERVAL '3 days'),
('b3333333-3333-3333-3333-333333333333', '0b7a1535-27f2-4351-8462-7d901f1cc095', 'a1111111-1111-1111-1111-111111111111', NOW() + INTERVAL '1 day', 'pending', NOW())
ON CONFLICT (id) DO NOTHING;

-- Insert test notifications
INSERT INTO notifications (user_id, title, message, type) VALUES
('a5555555-5555-5555-5555-555555555555', 'Shipment Update', 'Your shipment is now in transit', 'info'),
('a5555555-5555-5555-5555-555555555555', 'Delivery Confirmed', 'Your package has been delivered', 'success'),
('a6666666-6666-6666-6666-666666666666', 'New Assignment', 'You have a new delivery assignment', 'warning');

-- Insert test invoices
INSERT INTO invoices (customer_id, shipment_id, amount, tax_amount, total_amount, status, due_date, description) VALUES
('a5555555-5555-5555-5555-555555555555', '75bb215b-e2e9-49b5-8b1d-430001e32d16', 150.00, 15.00, 165.00, 'paid', NOW() - INTERVAL '5 days', 'Shipment delivery fee'),
('a6666666-6666-6666-6666-666666666666', 'ada7c768-af85-4333-b1c6-58ab4f8677c7', 200.00, 20.00, 220.00, 'pending', NOW() + INTERVAL '10 days', 'Express delivery fee'),
('a5555555-5555-5555-5555-555555555555', 'e6666666-6666-6666-6666-666666666666', 350.00, 35.00, 385.00, 'overdue', NOW() - INTERVAL '3 days', 'Freight charges');

-- Insert test driver earnings
INSERT INTO driver_earnings (driver_id, assignment_id, amount, bonus, deductions, total_amount, status, payment_date) VALUES
('a1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 75.00, 10.00, 5.00, 80.00, 'paid', NOW() - INTERVAL '2 days'),
('a2222222-2222-2222-2222-222222222222', 'b2222222-2222-2222-2222-222222222222', 100.00, 15.00, 0.00, 115.00, 'paid', NOW() - INTERVAL '1 day'),
('a1111111-1111-1111-1111-111111111111', 'b3333333-3333-3333-3333-333333333333', 50.00, 5.00, 0.00, 55.00, 'pending', NULL);

-- Insert test audit logs
INSERT INTO audit_logs (user_id, action, entity_type, entity_id, details) VALUES
('a7777777-7777-7777-7777-777777777777', 'create', 'user', 'a5555555-5555-5555-5555-555555555555', '{"role": "customer"}'),
('a7777777-7777-7777-7777-777777777777', 'update', 'shipment', '75bb215b-e2e9-49b5-8b1d-430001e32d16', '{"status": "in_transit"}'),
('a3333333-3333-3333-3333-333333333333', 'create', 'shipment', 'e4444444-4444-4444-4444-444444444444', '{"origin_warehouse": "c4444444"}');

-- Create custom user function
CREATE OR REPLACE FUNCTION public.create_custom_user(
  email TEXT, 
  password TEXT, 
  name TEXT, 
  phone TEXT DEFAULT NULL, 
  role TEXT DEFAULT 'customer'
) RETURNS void 
LANGUAGE plpgsql 
SECURITY DEFINER 
AS $$
INSERT INTO public.users (email, password, name, phone, role) 
VALUES (email, password, name, phone, role);
$$;

-- Create get_user_info function
CREATE OR REPLACE FUNCTION public.get_user_info(email TEXT)
RETURNS TABLE(id UUID, email TEXT, name TEXT, phone TEXT, role TEXT)
LANGUAGE plpgsql 
AS $$
SELECT id, email, name, phone, role FROM public.users WHERE public.users.email = email;
$$;

-- Create authenticate_user function
CREATE OR REPLACE FUNCTION public.authenticate_user(p_email TEXT, p_password TEXT)
RETURNS TABLE(success BOOLEAN, user_id UUID, name TEXT, role TEXT, phone TEXT)
LANGUAGE plpgsql 
AS $$
BEGIN
  RETURN QUERY 
  SELECT CASE WHEN password = p_password THEN true ELSE false END, 
         id, name, role, phone
  FROM public.users WHERE email = p_email;
END;
$$;
