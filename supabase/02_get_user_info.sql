CREATE OR REPLACE FUNCTION public.get_user_info(user_email TEXT)
RETURNS TABLE(id UUID, email TEXT, name TEXT, phone TEXT, role TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY 
  SELECT u.id, u.email, u.name, u.phone, u.role 
  FROM public.users u 
  WHERE u.email = user_email;
END;
$$