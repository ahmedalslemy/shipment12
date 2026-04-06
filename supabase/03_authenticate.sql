CREATE OR REPLACE FUNCTION public.authenticate_user(p_email TEXT, p_password TEXT)
RETURNS TABLE(success BOOLEAN, user_id UUID, name TEXT, role TEXT, phone TEXT)
LANGUAGE plpgsql 
AS $body$
BEGIN
  RETURN QUERY 
  SELECT CASE WHEN password = p_password THEN true ELSE false END, 
         id, name, role, phone
  FROM public.users WHERE email = p_email;
END;
$body$;