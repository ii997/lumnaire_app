-- Create hiring_requests table
CREATE TABLE hiring_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Foreign keys
  client_id UUID REFERENCES clients(id) ON DELETE CASCADE,
  developer_id TEXT NOT NULL,
  
  -- Project details
  project_title TEXT NOT NULL CHECK (char_length(project_title) >= 5),
  project_description TEXT NOT NULL CHECK (char_length(project_description) >= 20),
  budget TEXT NOT NULL,
  start_date DATE NOT NULL,
  duration TEXT NOT NULL,
  
  -- Contact information
  contact_email TEXT NOT NULL,
  contact_phone TEXT,
  message TEXT,
  
  -- Status tracking
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'in_progress', 'completed', 'cancelled')),
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster queries
CREATE INDEX idx_hiring_requests_client_id ON hiring_requests(client_id);
CREATE INDEX idx_hiring_requests_developer_id ON hiring_requests(developer_id);
CREATE INDEX idx_hiring_requests_status ON hiring_requests(status);

-- Enable Row Level Security
ALTER TABLE hiring_requests ENABLE ROW LEVEL SECURITY;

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

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_hiring_requests_updated_at
  BEFORE UPDATE ON hiring_requests
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
