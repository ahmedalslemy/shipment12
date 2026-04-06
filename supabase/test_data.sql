-- Test Data for Shipment Application
-- Run this SQL to add test data to all tables

-- First, add more users with proper roles
-- Note: You may need to first drop or update existing users

-- Add additional users
INSERT INTO users (id, email, password, role, name, phone, created_at) VALUES
('a1111111-1111-1111-1111-111111111111', 'driver1@shipment.app', 'driver123', 'driver', 'John Driver', '+1-555-1001', NOW()),
('a2222222-2222-2222-2222-222222222222', 'driver2@shipment.app', 'driver123', 'driver', 'Jane Driver', '+1-555-1002', NOW()),
('a3333333-3333-3333-3333-333333333333', 'staff1@shipment.app', 'staff123', 'staff', 'Bob Staff', '+1-555-2001', NOW()),
('a4444444-4444-4444-4444-444444444444', 'staff2@shipment.app', 'staff123', 'staff', 'Alice Staff', '+1-555-2002', NOW()),
('a5555555-5555-5555-5555-555555555555', 'customer1@shipment.app', 'customer123', 'customer', 'Mike Customer', '+1-555-3001', NOW()),
('a6666666-6666-6666-6666-666666666666', 'customer2@shipment.app', 'customer123', 'customer', 'Sarah Customer', '+1-555-3002', NOW()),
('a7777777-7777-7777-7777-777777777777', 'admin2@shipment.app', 'admin123', 'admin', 'Super Admin', '+1-555-0001', NOW())
ON CONFLICT (id) DO UPDATE SET email = EXCLUDED.email;

-- Update existing customers to have proper customer IDs
UPDATE shipments SET customer_id = 'a5555555-5555-5555-5555-555555555555' 
WHERE id = '75bb215b-e2e9-49b5-8b1d-430001e32d16';

UPDATE shipments SET customer_id = 'a6666666-6666-6666-6666-666666666666' 
WHERE id = 'ada7c768-af85-4333-b1c6-58ab4f8677c7';

-- Add origin warehouse to shipments
UPDATE shipments SET origin_warehouse_id = '10e2f211-bc7d-419b-bd52-8adfaad1d4ff' 
WHERE id = '75bb215b-e2e9-49b5-8b1d-430001e32d16';

UPDATE shipments SET origin_warehouse_id = 'd8e131d2-bca9-4d8a-91e5-5101913b42c3' 
WHERE id = 'ada7c768-af85-4333-b1c6-58ab4f8677c7';

UPDATE shipments SET origin_warehouse_id = '29b34849-b215-4115-89b5-9d2e5132c1be' 
WHERE id = '0b7a1535-27f2-4351-8462-7d901f1cc095';

-- Assign drivers to vehicles (use 'en_route' status instead of 'assigned')
UPDATE vehicles SET driver_id = 'a1111111-1111-1111-1111-111111111111', status = 'en_route'
WHERE id = '56dbf338-5792-45a5-93fe-f91369edad59';

UPDATE vehicles SET driver_id = 'a2222222-2222-2222-2222-222222222222', status = 'en_route'
WHERE id = '3236f7b0-9088-404b-8b4d-8587a004c633';

-- Update some shipments to have drivers and different statuses
UPDATE shipments SET driver_id = 'a1111111-1111-1111-1111-111111111111', status = 'in_transit'
WHERE id = '75bb215b-e2e9-49b5-8b1d-430001e32d16';

UPDATE shipments SET driver_id = 'a2222222-2222-2222-2222-222222222222', status = 'delivered'
WHERE id = 'ada7c768-af85-4333-b1c6-58ab4f8677c7';

-- Insert assignments (status must be: pending, accepted, rejected, or completed)
-- Columns: id, shipment_id, driver_id, assignment_date, status, created_at
INSERT INTO assignments (id, shipment_id, driver_id, assignment_date, status, created_at) VALUES
('b1111111-1111-1111-1111-111111111111', '75bb215b-e2e9-49b5-8b1d-430001e32d16', 'a1111111-1111-1111-1111-111111111111', NOW() - INTERVAL '1 day', 'accepted', NOW() - INTERVAL '1 day'),
('b2222222-2222-2222-2222-222222222222', 'ada7c768-af85-4333-b1c6-58ab4f8677c7', 'a2222222-2222-2222-2222-222222222222', NOW() - INTERVAL '3 days', 'completed', NOW() - INTERVAL '3 days'),
('b3333333-3333-3333-3333-333333333333', '0b7a1535-27f2-4351-8462-7d901f1cc095', 'a1111111-1111-1111-1111-111111111111', NOW() + INTERVAL '1 day', 'pending', NOW())
ON CONFLICT (id) DO NOTHING;

-- Add more warehouses
INSERT INTO warehouses (id, name, address, capacity, current_occupancy, created_at) VALUES
('c4444444-4444-4444-4444-444444444444', 'Southern Distribution', '111 South Road, Sunny Town, ST 40111', 12000, 6500, NOW()),
('c5555555-5555-5555-5555-555555555555', 'Northern Hub', '222 North Ave, Cold City, CC 50112', 9000, 4200, NOW())
ON CONFLICT (id) DO NOTHING;

-- Add more vehicles
INSERT INTO vehicles (id, driver_id, license_plate, make, model, capacity, current_location, status, created_at) VALUES
('d4444444-4444-4444-4444-444444444444', NULL, 'GHI-3456', 'RAM', 'ProMaster', 3200, '41.8781,-87.6298', 'available', NOW()),
('d5555555-5555-5555-5555-555555555555', NULL, 'JKL-7890', 'Ford', 'E-Transit', 2800, '39.7392,-104.9903', 'available', NOW()),
('d6666666-6666-6666-6666-666666666666', NULL, 'MNO-1122', 'Chevrolet', 'Silverado', 2500, '33.4484,-112.0740', 'maintenance', NOW())
ON CONFLICT (id) DO NOTHING;

-- Add more shipments
INSERT INTO shipments (id, customer_id, driver_id, origin_warehouse_id, destination_address, status, pickup_date, delivery_date, item_description, weight, volume, created_at) VALUES
('e4444444-4444-4444-4444-444444444444', 'a5555555-5555-5555-5555-555555555555', NULL, 'c4444444-4444-4444-4444-444444444444', '555 New Home St, Suburbia, SU 60113', 'pending', NOW() + INTERVAL '2 days', NOW() + INTERVAL '4 days', 'Furniture Set', 180.00, 15.50, NOW()),
('e5555555-5555-5555-5555-555555555555', 'a6666666-6666-6666-6666-666666666666', 'a2222222-2222-2222-2222-222222222222', 'c5555555-5555-5555-5555-555555555555', '666 Office Park, Business District, BD 70114', 'in_transit', NOW() - INTERVAL '1 day', NOW() + INTERVAL '1 day', 'Office Equipment', 75.50, 6.20, NOW()),
('e6666666-6666-6666-6666-666666666666', 'a5555555-5555-5555-5555-555555555555', 'a1111111-1111-1111-1111-111111111111', '10e2f211-bc7d-419b-bd52-8adfaad1d4ff', '777 Factory Way, Industrial Park, IP 80115', 'delivered', NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 days', 'Manufacturing Parts', 500.00, 25.00, NOW())
ON CONFLICT (id) DO NOTHING;