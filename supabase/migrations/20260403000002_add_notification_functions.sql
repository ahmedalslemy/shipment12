-- Function to get user notifications
CREATE OR REPLACE FUNCTION public.get_notifications(user_id_param UUID)
RETURNS TABLE(
  id UUID,
  user_id UUID,
  title TEXT,
  message TEXT,
  type TEXT,
  is_read BOOLEAN,
  created_at TIMESTAMP WITH TIME ZONE
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT n.id, n.user_id, n.title, n.message, n.type, n.is_read, n.created_at
  FROM notifications n
  WHERE n.user_id = user_id_param
  ORDER BY n.created_at DESC;
END;
$$;

-- Function to get user invoices
CREATE OR REPLACE FUNCTION public.get_invoices(user_id_param UUID)
RETURNS TABLE(
  id UUID,
  customer_id UUID,
  shipment_id UUID,
  amount DECIMAL(10,2),
  tax_amount DECIMAL(10,2),
  total_amount DECIMAL(10,2),
  status TEXT,
  due_date TIMESTAMP WITH TIME ZONE,
  paid_at TIMESTAMP WITH TIME ZONE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT i.id, i.customer_id, i.shipment_id, i.amount, i.tax_amount, i.total_amount, 
         i.status, i.due_date, i.paid_at, i.description, i.created_at
  FROM invoices i
  WHERE i.customer_id = user_id_param
  ORDER BY i.created_at DESC;
END;
$$;

-- Function to get driver earnings
CREATE OR REPLACE FUNCTION public.get_driver_earnings(driver_id_param UUID)
RETURNS TABLE(
  id UUID,
  driver_id UUID,
  assignment_id UUID,
  amount DECIMAL(10,2),
  bonus DECIMAL(10,2),
  deductions DECIMAL(10,2),
  total_amount DECIMAL(10,2),
  status TEXT,
  payment_date TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT de.id, de.driver_id, de.assignment_id, de.amount, de.bonus, de.deductions,
         de.total_amount, de.status, de.payment_date, de.created_at
  FROM driver_earnings de
  WHERE de.driver_id = driver_id_param
  ORDER BY de.created_at DESC;
END;
$$;

-- Function to get audit logs
CREATE OR REPLACE FUNCTION public.get_audit_logs(
  limit_param INT DEFAULT 50,
  user_id_param UUID DEFAULT NULL
)
RETURNS TABLE(
  id UUID,
  user_id UUID,
  action TEXT,
  entity_type TEXT,
  entity_id UUID,
  details JSONB,
  ip_address TEXT,
  created_at TIMESTAMP WITH TIME ZONE
)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT al.id, al.user_id, al.action, al.entity_type, al.entity_id, 
         al.details, al.ip_address, al.created_at
  FROM audit_logs al
  WHERE user_id_param IS NULL OR al.user_id = user_id_param
  ORDER BY al.created_at DESC
  LIMIT limit_param;
END;
$$;

-- Function to create a notification
CREATE OR REPLACE FUNCTION public.create_notification(
  user_id_param UUID,
  title_param TEXT,
  message_param TEXT,
  type_param TEXT DEFAULT 'info'
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  new_id UUID;
BEGIN
  INSERT INTO notifications (user_id, title, message, type)
  VALUES (user_id_param, title_param, message_param, type_param)
  RETURNING id INTO new_id;
  RETURN new_id;
END;
$$;

-- Function to create an invoice
CREATE OR REPLACE FUNCTION public.create_invoice(
  customer_id_param UUID,
  shipment_id_param UUID,
  amount_param DECIMAL(10,2),
  tax_param DECIMAL(10,2),
  description_param TEXT,
  due_date_param TIMESTAMP WITH TIME ZONE
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  new_id UUID;
  total DECIMAL(10,2);
BEGIN
  total := amount_param + tax_param;
  INSERT INTO invoices (customer_id, shipment_id, amount, tax_amount, total_amount, description, due_date)
  VALUES (customer_id_param, shipment_id_param, amount_param, tax_param, total, description_param, due_date_param)
  RETURNING id INTO new_id;
  RETURN new_id;
END;
$$;

-- Function to mark notification as read
CREATE OR REPLACE FUNCTION public.mark_notification_read(notification_id UUID)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE notifications
  SET is_read = true
  WHERE id = notification_id;
END;
$$;