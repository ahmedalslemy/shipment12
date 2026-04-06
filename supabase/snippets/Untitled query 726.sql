-- Fix for infinite recursion in RLS policies on users table
-- This script drops and recreates the RLS policies to fix the recursion issue

-- First, disable RLS to allow us to fix the policies
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;

-- Drop existing policies (ignore errors if they don't exist)
DROP POLICY IF EXISTS "Allow authenticated users to read all users" ON public.users;
DROP POLICY IF EXISTS "Allow users to update own profile" ON public.users;
DROP POLICY IF EXISTS "Allow admins to do everything" ON public.users;
DROP POLICY IF EXISTS "Allow service role full access" ON public.users;
DROP POLICY IF EXISTS "Allow read users for authenticated" ON public.users;
DROP POLICY IF EXISTS "Allow update own user" ON public.users;
DROP POLICY IF EXISTS "users_read_policy" ON public.users;
DROP POLICY IF EXISTS "users_update_own_policy" ON public.users;
DROP POLICY IF EXISTS "users_service_role_policy" ON public.users;

-- Create simpler, non-recursive policies
-- Policy 1: Allow all authenticated users to read users (for admins/staff to view user list)
CREATE POLICY "Allow read users for authenticated"
ON public.users
FOR SELECT
TO authenticated
USING (true);

-- Policy 2: Allow users to update their own profile
CREATE POLICY "Allow update own user"
ON public.users
FOR UPDATE
TO authenticated
USING (auth.uid() = id::uuid)
WITH CHECK (auth.uid() = id::uuid);

-- Policy 3: Allow service role to do everything
CREATE POLICY "Allow service role full access"
ON public.users
FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

-- Re-enable RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Verify the policies are created correctly
SELECT policyname, cmd, qual, with_check 
FROM pg_policies 
WHERE tablename = 'users';