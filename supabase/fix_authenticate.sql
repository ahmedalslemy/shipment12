-- Create authenticate_user function (drop existing first)
DROP FUNCTION IF EXISTS public.authenticate_user(TEXT, TEXT);

CREATE OR REPLACE FUNCTION public.authenticate_user(p_email TEXT, p_password TEXT)
RETURNS TABLE(success BOOLEAN, user_id UUID, name TEXT, role TEXT, phone TEXT)
LANGUAGE plpgsql 
AS $$
BEGIN
  RETURN QUERY 
  SELECT CASE WHEN users.password = p_password THEN true ELSE false END, 
         users.id, users.name, users.role, users.phone
  FROM public.users WHERE users.email = p_email;
END;
$$;
