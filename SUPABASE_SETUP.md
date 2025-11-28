# Supabase Database Setup Guide

## Step 1: Add Your Supabase Credentials to `.env`

Open your `.env` file and add your Supabase credentials:

```env
# Clerk Authentication
CLERK_PUBLISHABLE_KEY=pk_test_your_actual_key

# Supabase
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your_actual_anon_key
```

**Where to find these:**

1. Go to your [Supabase Dashboard](https://app.supabase.com)
2. Select your project
3. Go to **Settings** → **API**
4. Copy the **Project URL** (SUPABASE_URL)
5. Copy the **anon/public** key (SUPABASE_ANON_KEY)

---

## Step 2: Create the Developers Table

In your Supabase SQL Editor, run this SQL to create the `developers` table:

```sql
-- Create developers table
CREATE TABLE developers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  name TEXT NOT NULL,
  title TEXT NOT NULL,
  avatar_asset_path TEXT,
  skills TEXT[], -- Array of skills
  hourly_rate DECIMAL(10, 2),
  rating DECIMAL(3, 2) CHECK (rating >= 0 AND rating <= 5),
  review_count INTEGER DEFAULT 0,
  is_available BOOLEAN DEFAULT true,
  github_url TEXT,
  linkedin_url TEXT,
  portfolio_url TEXT
);

-- Create index for faster queries
CREATE INDEX idx_developers_created_at ON developers(created_at DESC);
CREATE INDEX idx_developers_name ON developers(name);
CREATE INDEX idx_developers_skills ON developers USING GIN(skills);

-- Enable Row Level Security
ALTER TABLE developers ENABLE ROW LEVEL SECURITY;

-- Policy: Allow authenticated users to read all developers
CREATE POLICY "Authenticated users can view developers"
  ON developers
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Only service role can insert/update/delete
-- (You can customize this based on your auth setup)
CREATE POLICY "Service role can manage developers"
  ON developers
  FOR ALL
  TO service_role
  USING (true);

-- Create trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_developers_updated_at
  BEFORE UPDATE ON developers
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
```

---

## Step 3: Insert Sample Data (Optional)

Add some sample developers to test:

```sql
INSERT INTO developers (name, title, avatar_asset_path, skills, hourly_rate, rating, review_count, is_available, github_url, linkedin_url, portfolio_url)
VALUES
  (
    'Sarah Johnson',
    'Senior Flutter Developer',
    'assets/avatars/sarah.jpg',
    ARRAY['Flutter', 'Dart', 'Firebase', 'State Management'],
    85.00,
    4.8,
    42,
    true,
    'https://github.com/sarahjohnson',
    'https://linkedin.com/in/sarahjohnson',
    'https://sarahjohnson.dev'
  ),
  (
    'Michael Chen',
    'Full Stack Developer',
    'assets/avatars/michael.jpg',
    ARRAY['React', 'Node.js', 'TypeScript', 'MongoDB'],
    75.00,
    4.9,
    58,
    true,
    'https://github.com/michaelchen',
    'https://linkedin.com/in/michaelchen',
    'https://michaelchen.io'
  ),
  (
    'Emma Williams',
    'UI/UX Designer & Developer',
    'assets/avatars/emma.jpg',
    ARRAY['Figma', 'Flutter', 'Design Systems', 'Animations'],
    70.00,
    5.0,
    31,
    false,
    'https://github.com/emmawilliams',
    'https://linkedin.com/in/emmawilliams',
    'https://emmawilliams.design'
  );
```

---

## Step 4: Configure Clerk JWT Template (CRITICAL)

This step is **essential** to fix the "JWT cryptographic operation failed" error.

1.  **Get Supabase JWT Secret**:

    - Go to **Supabase Dashboard** → **Settings** (gear icon) → **API**.
    - Scroll down to **JWT Settings**.
    - Copy the **JWT Secret**.

2.  **Configure Clerk**:
    - Go to **Clerk Dashboard** → **JWT Templates**.
    - Click **New Template** and select **Supabase**.
    - **Name**: `supabase` (must be lowercase).
    - **Signing Key**: Paste the **Supabase JWT Secret** you copied in step 1.
    - **Claims**: The default claims are usually fine. Ensure `aud` is set to `authenticated` (Clerk usually does this automatically for the Supabase template).
    - Click **Apply Changes**.

> **Why?** This ensures Clerk signs the token with the same secret key that Supabase uses to verify it. Without this, Supabase cannot trust the token.

## Step 5: Verify Clerk Integration in Supabase

1. In your Supabase Dashboard, go to **Authentication** → **Settings** → **Third-Party Auth**
2. Check if **Clerk** is listed as a provider
3. If configured in Clerk dashboard, it should show your Clerk domain

---

## Step 5: Test the Integration

Run your Flutter app:

```bash
flutter run
```

The app should:

1. ✅ Initialize Supabase on startup
2. ✅ Log in via Clerk
3. ✅ Automatically use Clerk JWT for database queries
4. ✅ Fetch developers from Supabase (once you update the controller)

---

## Row Level Security (RLS) Explained

The RLS policies ensure:

- **Authenticated users** (anyone with a valid Clerk JWT) can **read** developers
- **Service role** (admin/backend) can create/update/delete developers

You can customize these policies based on your needs. For example:

- Allow users to update their own developer profile
- Add admin role checks using JWT claims
- Implement more granular permissions

---

## Step 6: Create the Reviews Table

In your Supabase SQL Editor, run this SQL to create the `reviews` table:

```sql
-- Create reviews table
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  developer_id UUID NOT NULL REFERENCES developers(id) ON DELETE CASCADE,
  reviewer_name TEXT NOT NULL,
  reviewer_avatar_url TEXT,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT NOT NULL,
  project_type TEXT, -- e.g., "Mobile App", "Web Development"
  helpful_count INTEGER DEFAULT 0
);

-- Create indexes for faster queries
CREATE INDEX idx_reviews_developer_id ON reviews(developer_id);
CREATE INDEX idx_reviews_created_at ON reviews(created_at DESC);
CREATE INDEX idx_reviews_rating ON reviews(rating);

-- Enable Row Level Security
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can read reviews (public data)
CREATE POLICY "Anyone can view reviews"
  ON reviews
  FOR SELECT
  USING (true);

-- Policy: Authenticated users can insert reviews
CREATE POLICY "Authenticated users can create reviews"
  ON reviews
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Policy: Users can update their own reviews (optional)
-- You can add user_id column to track review ownership if needed
```

### Insert Sample Reviews (Optional)

Add some sample reviews to test the UI:

```sql
-- First, get a developer ID from your developers table
-- Replace 'YOUR_DEVELOPER_ID' with an actual UUID from your developers table

INSERT INTO reviews (developer_id, reviewer_name, reviewer_avatar_url, rating, comment, project_type, helpful_count)
VALUES
  (
    'YOUR_DEVELOPER_ID',
    'John Smith',
    'https://i.pravatar.cc/150?img=12',
    5,
    'Absolutely fantastic developer! Delivered our mobile app ahead of schedule with exceptional quality. Communication was excellent throughout the project.',
    'Mobile App Development',
    12
  ),
  (
    'YOUR_DEVELOPER_ID',
    'Emily Rodriguez',
    'https://i.pravatar.cc/150?img=45',
    5,
    'Best developer I''ve worked with. Clean code, great architecture, and very responsive to feedback. Highly recommended!',
    'E-commerce Platform',
    8
  ),
  (
    'YOUR_DEVELOPER_ID',
    'David Chen',
    'https://i.pravatar.cc/150?img=33',
    4,
    'Very skilled and professional. The project was completed successfully, though there were some minor delays. Overall great experience.',
    'Web Dashboard',
    5
  ),
  (
    'YOUR_DEVELOPER_ID',
    'Sarah Johnson',
    'https://i.pravatar.cc/150?img=28',
    5,
    'Exceptional work on our Flutter app! The UI is beautiful and performance is outstanding. Will definitely hire again.',
    'Social Media App',
    15
  ),
  (
    'YOUR_DEVELOPER_ID',
    'Michael Brown',
    'https://i.pravatar.cc/150?img=51',
    4,
    'Good developer with solid technical skills. Delivered what was promised. Would work with again.',
    'Business App',
    3
  );
```

---

## Next Steps

After completing the database setup:

1. Update your `HomeController` to use `DeveloperDatabaseService`
2. Update `HomeBinding` to provide the service
3. Test fetching data from Supabase
4. Implement create/update/delete if needed

The services are already created:

- ✅ `lib/services/supabase_service.dart`
- ✅ `lib/services/developer_database_service.dart`

Ready to proceed with controller updates!
