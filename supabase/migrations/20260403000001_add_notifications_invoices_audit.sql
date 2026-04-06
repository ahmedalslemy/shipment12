-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT NOT NULL DEFAULT 'info', -- info, warning, error, success
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create invoices table
CREATE TABLE IF NOT EXISTS invoices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL,
  shipment_id UUID,
  amount DECIMAL(10, 2) NOT NULL,
  tax_amount DECIMAL(10, 2) DEFAULT 0,
  total_amount DECIMAL(10, 2) NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending', -- pending, paid, overdue, cancelled
  due_date TIMESTAMP WITH TIME ZONE,
  paid_at TIMESTAMP WITH TIME ZONE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create audit_logs table
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL, -- user, shipment, vehicle, warehouse, assignment
  entity_id UUID,
  details JSONB,
  ip_address TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create driver_earnings table
CREATE TABLE IF NOT EXISTS driver_earnings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id UUID NOT NULL,
  assignment_id UUID NOT NULL,
  amount DECIMAL(10, 2) NOT NULL,
  bonus DECIMAL(10, 2) DEFAULT 0,
  deductions DECIMAL(10, 2) DEFAULT 0,
  total_amount DECIMAL(10, 2) NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending', -- pending, approved, paid
  payment_date TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert test data for notifications
INSERT INTO notifications (user_id, title, message, type) VALUES
('a5555555-5555-5555-5555-555555555555', 'Shipment Update', 'Your shipment is now in transit', 'info'),
('a5555555-5555-5555-5555-555555555555', 'Delivery Confirmed', 'Your package has been delivered', 'success'),
('a6666666-6666-6666-6666-666666666666', 'New Assignment', 'You have a new delivery assignment', 'warning');

-- Insert test data for invoices
INSERT INTO invoices (customer_id, shipment_id, amount, tax_amount, total_amount, status, due_date, description) VALUES
('a5555555-5555-5555-5555-555555555555', '75bb215b-e2e9-49b5-8b1d-430001e32d16', 150.00, 15.00, 165.00, 'paid', NOW() - INTERVAL '5 days', 'Shipment delivery fee'),
('a6666666-6666-6666-6666-666666666666', 'ada7c768-af85-4333-b1c6-58ab4f8677c7', 200.00, 20.00, 220.00, 'pending', NOW() + INTERVAL '10 days', 'Express delivery fee'),
('a5555555-5555-5555-5555-555555555555', 'e6666666-6666-6666-6666-666666666666', 350.00, 35.00, 385.00, 'overdue', NOW() - INTERVAL '3 days', 'Freight charges');

-- Insert test data for driver earnings
INSERT INTO driver_earnings (driver_id, assignment_id, amount, bonus, deductions, total_amount, status, payment_date) VALUES
('a1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 75.00, 10.00, 5.00, 80.00, 'paid', NOW() - INTERVAL '2 days'),
('a2222222-2222-2222-2222-222222222222', 'b2222222-2222-2222-2222-222222222222', 100.00, 15.00, 0.00, 115.00, 'paid', NOW() - INTERVAL '1 day'),
('a1111111-1111-1111-1111-111111111111', 'b3333333-3333-3333-3333-333333333333', 50.00, 5.00, 0.00, 55.00, 'pending', NULL);

-- Insert test data for audit logs
INSERT INTO audit_logs (user_id, action, entity_type, entity_id, details) VALUES
('a7777777-7777-7777-7777-777777777777', 'create', 'user', 'a5555555-5555-5555-5555-555555555555', '{"role": "customer"}'),
('a7777777-7777-7777-7777-777777777777', 'update', 'shipment', '75bb215b-e2e9-49b5-8b1d-430001e32d16', '{"status": "in_transit"}'),
('a3333333-3333-3333-3333-333333333333', 'create', 'shipment', 'e4444444-4444-4444-4444-444444444444', '{"origin_warehouse": "c4444444"}');