-- Create clients table for Clerk user sync
CREATE TABLE IF NOT EXISTS public.clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  clerk_user_id TEXT UNIQUE NOT NULL,
  email TEXT,
  first_name TEXT,
  last_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;

-- Policy: Users can read their own data
-- The JWT from Clerk contains 'sub' claim with the user's Clerk ID
CREATE POLICY "Users can read own client data"
  ON public.clients
  FOR SELECT
  USING (
    auth.jwt() ->> 'sub' = clerk_user_id
  );

-- Policy: Users can update their own data
CREATE POLICY "Users can update own client data"
  ON public.clients
  FOR UPDATE
  USING (
    auth.jwt() ->> 'sub' = clerk_user_id
  );

-- Policy: Allow inserts (for initial user creation)
-- This allows the authenticated client to create their own record
CREATE POLICY "Users can insert own client data"
  ON public.clients
  FOR INSERT
  WITH CHECK (
    auth.jwt() ->> 'sub' = clerk_user_id
  );

-- Create index for faster lookups by Clerk user ID
CREATE INDEX idx_clients_clerk_user_id ON public.clients(clerk_user_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_at
CREATE TRIGGER update_clients_updated_at
  BEFORE UPDATE ON public.clients
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Optional: Add comment to table
COMMENT ON TABLE public.clients IS 'Stores user data synced from Clerk authentication';
COMMENT ON COLUMN public.clients.clerk_user_id IS 'Unique identifier from Clerk (matches JWT sub claim)';
