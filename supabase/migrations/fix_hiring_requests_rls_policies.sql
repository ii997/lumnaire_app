-- Fix RLS policies for hiring_requests table
-- The issue: auth.uid() returns NULL with Clerk JWT, we need to use auth.jwt() ->> 'sub'

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view own hiring requests" ON hiring_requests;
DROP POLICY IF EXISTS "Users can create hiring requests" ON hiring_requests;
DROP POLICY IF EXISTS "Users can update own hiring requests" ON hiring_requests;
DROP POLICY IF EXISTS "Users can delete own hiring requests" ON hiring_requests;

-- RLS Policy: Users can only view their own requests
CREATE POLICY "Users can view own hiring requests"
  ON hiring_requests
  FOR SELECT
  USING (auth.jwt() ->> 'sub' = (SELECT clerk_user_id FROM clients WHERE id = client_id));

-- RLS Policy: Users can create their own requests
CREATE POLICY "Users can create hiring requests"
  ON hiring_requests
  FOR INSERT
  WITH CHECK (auth.jwt() ->> 'sub' = (SELECT clerk_user_id FROM clients WHERE id = client_id));

-- RLS Policy: Users can update their own requests
CREATE POLICY "Users can update own hiring requests"
  ON hiring_requests
  FOR UPDATE
  USING (auth.jwt() ->> 'sub' = (SELECT clerk_user_id FROM clients WHERE id = client_id));

-- RLS Policy: Users can delete their own requests
CREATE POLICY "Users can delete own hiring requests"
  ON hiring_requests
  FOR DELETE
  USING (auth.jwt() ->> 'sub' = (SELECT clerk_user_id FROM clients WHERE id = client_id));
