-- Create create_custom_user function (drop existing first)
DROP FUNCTION IF EXISTS public.create_custom_user(TEXT, TEXT, TEXT, TEXT, TEXT);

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
$$;

-- Create get_user_info function (drop existing first)
DROP FUNCTION IF EXISTS public.get_user_info(TEXT);

CREATE OR REPLACE FUNCTION public.get_user_info(user_email TEXT)
RETURNS TABLE(id UUID, email TEXT, name TEXT, phone TEXT, role TEXT)
LANGUAGE plpgsql 
AS $$
BEGIN
  RETURN QUERY 
  SELECT id, email, name, phone, role FROM public.users WHERE email = user_email;
END;
$$;

-- Create authenticate_user function (drop existing first)
DROP FUNCTION IF EXISTS public.authenticate_user(TEXT, TEXT);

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

-- Create update_custom_user function
DROP FUNCTION IF EXISTS public.update_custom_user(TEXT, TEXT, TEXT);

CREATE OR REPLACE FUNCTION public.update_custom_user(
  email TEXT,
  name TEXT DEFAULT NULL,
  phone TEXT DEFAULT NULL
) RETURNS void 
LANGUAGE plpgsql 
AS $$
BEGIN
  UPDATE public.users 
  SET name = COALESCE(name, name),
      phone = COALESCE(phone, phone)
  WHERE email = update_custom_user.email;
END;
$$;
