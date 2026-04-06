-- Simple test function
CREATE OR REPLACE FUNCTION public.test_function()
RETURNS TEXT
LANGUAGE plpgsql
AS $body$
RETURN 'test';
$body$;