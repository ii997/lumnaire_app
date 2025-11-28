-- Migration: Switch from Clerk Auth to Supabase Auth
-- This creates fresh tables with Supabase user IDs

-- ============================================================================
-- STEP 1: Drop old Clerk-based tables and policies
-- ============================================================================

-- Drop old policies first
DROP POLICY IF EXISTS "Users can read own client data" ON public.clients;
DROP POLICY IF EXISTS "Users can update own client data" ON public.clients;
DROP POLICY IF EXISTS "Users can insert own client data" ON public.clients;

DROP POLICY IF EXISTS "Users can read own hiring requests" ON public.hiring_requests;
DROP POLICY IF EXISTS "Users can create hiring requests" ON public.hiring_requests;
DROP POLICY IF EXISTS "Users can update own hiring requests" ON public.hiring_requests;
DROP POLICY IF EXISTS "Users can delete own hiring requests" ON public.hiring_requests;

-- Drop old tables
DROP TABLE IF EXISTS public.hiring_requests CASCADE;
DROP TABLE IF EXISTS public.clients CASCADE;

-- ============================================================================
-- STEP 2: Create new clients table with Supabase auth
-- ============================================================================

CREATE TABLE public.clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  supabase_user_id UUID UNIQUE NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  first_name TEXT,
  last_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;

-- RLS Policies using Supabase auth
CREATE POLICY "Users can read own client data"
  ON public.clients
  FOR SELECT
  USING (auth.uid() = supabase_user_id);

CREATE POLICY "Users can update own client data"
  ON public.clients
  FOR UPDATE
  USING (auth.uid() = supabase_user_id);

CREATE POLICY "Users can insert own client data"
  ON public.clients
  FOR INSERT
  WITH CHECK (auth.uid() = supabase_user_id);

-- Create index for faster lookups
CREATE INDEX idx_clients_supabase_user_id ON public.clients(supabase_user_id);

-- Create updated_at trigger
CREATE TRIGGER update_clients_updated_at
  BEFORE UPDATE ON public.clients
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Add comments
COMMENT ON TABLE public.clients IS 'Stores user data synced from Supabase authentication';
COMMENT ON COLUMN public.clients.supabase_user_id IS 'References auth.users(id) - Supabase user ID';

-- ============================================================================
-- STEP 3: Create new hiring_requests table
-- ============================================================================

CREATE TABLE public.hiring_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  developer_id UUID NOT NULL REFERENCES public.developers(id) ON DELETE CASCADE,
  project_title TEXT NOT NULL,
  project_description TEXT NOT NULL,
  budget_min DECIMAL(10, 2),
  budget_max DECIMAL(10, 2),
  timeline TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'completed')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.hiring_requests ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can read own hiring requests"
  ON public.hiring_requests
  FOR SELECT
  USING (auth.uid() = (SELECT supabase_user_id FROM clients WHERE id = client_id));

CREATE POLICY "Users can create hiring requests"
  ON public.hiring_requests
  FOR INSERT
  WITH CHECK (auth.uid() = (SELECT supabase_user_id FROM clients WHERE id = client_id));

CREATE POLICY "Users can update own hiring requests"
  ON public.hiring_requests
  FOR UPDATE
  USING (auth.uid() = (SELECT supabase_user_id FROM clients WHERE id = client_id));

CREATE POLICY "Users can delete own hiring requests"
  ON public.hiring_requests
  FOR DELETE
  USING (auth.uid() = (SELECT supabase_user_id FROM clients WHERE id = client_id));

-- Create indexes
CREATE INDEX idx_hiring_requests_client_id ON public.hiring_requests(client_id);
CREATE INDEX idx_hiring_requests_developer_id ON public.hiring_requests(developer_id);
CREATE INDEX idx_hiring_requests_status ON public.hiring_requests(status);

-- Create updated_at trigger
CREATE TRIGGER update_hiring_requests_updated_at
  BEFORE UPDATE ON public.hiring_requests
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Add comments
COMMENT ON TABLE public.hiring_requests IS 'Stores hiring requests from clients to developers';
COMMENT ON COLUMN public.hiring_requests.status IS 'Request status: pending, accepted, rejected, or completed';

-- ============================================================================
-- STEP 4: Create reviews table
-- ============================================================================

CREATE TABLE public.reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  developer_id UUID NOT NULL REFERENCES public.developers(id) ON DELETE CASCADE,
  reviewer_name TEXT NOT NULL,
  reviewer_avatar_url TEXT,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT NOT NULL,
  project_type TEXT,
  helpful_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Anyone can view reviews"
  ON public.reviews
  FOR SELECT
  USING (true);

CREATE POLICY "Authenticated users can create reviews"
  ON public.reviews
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Create indexes
CREATE INDEX idx_reviews_developer_id ON public.reviews(developer_id);
CREATE INDEX idx_reviews_created_at ON public.reviews(created_at DESC);
CREATE INDEX idx_reviews_rating ON public.reviews(rating);

-- Add comments
COMMENT ON TABLE public.reviews IS 'Stores reviews for developers';
COMMENT ON COLUMN public.reviews.rating IS 'Rating from 1 to 5 stars';
