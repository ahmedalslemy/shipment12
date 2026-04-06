-- Fix authenticate_user function to properly handle incorrect passwords
-- Run this SQL in Supabase SQL Editor to fix the authentication issue
-- The current function returns user info even when password is incorrect

CREATE OR REPLACE FUNCTION public.authenticate_user(p_email TEXT, p_password TEXT)
RETURNS TABLE(success BOOLEAN, user_id UUID, name TEXT, role TEXT, phone TEXT)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY 
  SELECT 
    CASE WHEN users.password = p_password THEN true ELSE false END,
    CASE WHEN users.password = p_password THEN users.id ELSE NULL END,
    CASE WHEN users.password = p_password THEN users.name ELSE NULL END,
    CASE WHEN users.password = p_password THEN users.role ELSE NULL END,
    CASE WHEN users.password = p_password THEN users.phone ELSE NULL END
  FROM public.users WHERE users.email = p_email;
END;
$$;