-- Fix get_user_info function parameter name
DROP FUNCTION IF EXISTS public.get_user_info(TEXT);

CREATE OR REPLACE FUNCTION public.get_user_info(user_email TEXT)
RETURNS TABLE(id UUID, email TEXT, name TEXT, phone TEXT, role TEXT)
LANGUAGE plpgsql 
AS $$
BEGIN
  RETURN QUERY 
  SELECT users.id, users.email, users.name, users.phone, users.role 
  FROM public.users 
  WHERE users.email = user_email;
END;
$$;