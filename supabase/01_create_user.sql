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
BEGIN
  INSERT INTO public.users (email, password, name, phone, role) 
  VALUES (email, password, name, phone, role);
END;
$$