-- Create create_custom_user function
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