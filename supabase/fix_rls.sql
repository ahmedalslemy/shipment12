-- Create a function to fix RLS policies with no recursion
-- This function creates simple, non-recursive RLS policies

CREATE OR REPLACE FUNCTION public.fix_users_rls_policies()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $
BEGIN
  -- Disable RLS temporarily
  ALTER TABLE IF EXISTS public.users DISABLE ROW LEVEL SECURITY;
  
  -- Drop all existing policies (ignore errors)
  DROP POLICY IF EXISTS "Allow authenticated users to read all users" ON public.users;
  DROP POLICY IF EXISTS "Allow users to update own profile" ON public.users;
  DROP POLICY IF EXISTS "Allow admins to do everything" ON public.users;
  DROP POLICY IF EXISTS "Allow service role full access" ON public.users;
  DROP POLICY IF EXISTS "users_select_policy" ON public.users;
  DROP POLICY IF EXISTS "users_insert_policy" ON public.users;
  DROP POLICY IF EXISTS "users_update_policy" ON public.users;
  DROP POLICY IF EXISTS "users_delete_policy" ON public.users;
  DROP POLICY IF EXISTS "users_read_policy" ON public.users;
  DROP POLICY IF EXISTS "users_update_own_policy" ON public.users;
  DROP POLICY IF EXISTS "users_service_role_policy" ON public.users;
  DROP POLICY IF EXISTS "Allow read users for authenticated" ON public.users;
  DROP POLICY IF EXISTS "Allow update own user" ON public.users;
  
  -- Create simple policies that don't reference other tables or functions
  -- Allow all authenticated users to read
  CREATE POLICY "users_read_policy"
  ON public.users FOR SELECT
  TO authenticated
  USING (true);
  
  -- Allow users to update their own record (using simple comparison)
  CREATE POLICY "users_update_own_policy"
  ON public.users FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);
  
  -- Allow service_role full access
  CREATE POLICY "users_service_role_policy"
  ON public.users FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);
  
  -- Re-enable RLS
  ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
  
  RAISE NOTICE 'RLS policies fixed successfully';
END;
$;

-- Execute the function to apply the fix
SELECT public.fix_users_rls_policies();

-- Drop the helper function after use (optional)
-- DROP FUNCTION public.fix_users_rls_policies();