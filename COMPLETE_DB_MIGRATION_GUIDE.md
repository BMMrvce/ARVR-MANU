# 🚀 COMPLETE DATABASE MIGRATION GUIDE
## AR Folk Heritage Platform - Full Setup with Edge Functions

---

## 📋 OVERVIEW

This guide walks you through:
1. **Database Schema** - Complete database tables, functions, indexes, and RLS policies
2. **Leaderboard Configuration** - Views, policies, and performance optimization
3. **Edge Functions** - Deploy AI-powered functions (Quiz generation, text summarization, text-to-speech)
4. **Environment Setup** - Configure your local and production environments
5. **Verification** - Test everything works

**Total Time**: ~30-45 minutes (includes database setup + edge functions)

---

## 🔑 WHAT YOU'LL NEED

### API Keys (Required)
- ✅ **Supabase Project URL** - From project settings
- ✅ **Supabase Anon/Publishable Key** - From project API settings
- ✅ **LOVABLE_API_KEY** - For quiz generation and text summarization edge functions
- ✅ **GOOGLE_TTS_API_KEY** - For text-to-speech edge function

### Tools
- ✅ Supabase Dashboard access (https://app.supabase.com)
- ✅ Supabase CLI (optional but recommended)
- ✅ Your project's `.env` file

---

## PHASE 1: DATABASE SETUP (15 minutes)

### Step 1.1: Create New Supabase Project

1. Go to [https://app.supabase.com](https://app.supabase.com)
2. Click "New project"
3. Select organization, enter project name
4. Create strong database password (save it!)
5. Select region closest to you
6. Wait 2-3 minutes for project to initialize
7. Copy your **Project URL** and **Anon Key** → save in a safe place

### Step 1.2: Apply Core Database Migration

**In Supabase Dashboard:**
1. Go to **SQL Editor** → Click **New Query**
2. Copy the entire script below and paste into the editor
3. Click **RUN** button
4. Wait for completion (~30 seconds)
5. Verify: Check for any errors in the output

**CORE MIGRATION SCRIPT:**

```sql
-- ============================================================================
-- Complete Migration Script for AR Folk Heritage Platform
-- Created: 2025-12-28
-- Description: Comprehensive database schema with admin panel functionality
-- ============================================================================

-- ============================================================================
-- 1. ENUMS
-- ============================================================================

CREATE TYPE public.app_role AS ENUM ('admin', 'moderator', 'user');
CREATE TYPE public.contribution_status AS ENUM ('pending', 'approved', 'rejected');

-- ============================================================================
-- 2. CORE TABLES
-- ============================================================================

-- User profiles table
CREATE TABLE public.profiles (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT,
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- User roles table for access control
CREATE TABLE public.user_roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  role app_role NOT NULL,
  assigned_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (user_id, role)
);

-- Monuments table
CREATE TABLE public.monuments (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  location TEXT NOT NULL,
  image_url TEXT NOT NULL,
  stories_count INTEGER NOT NULL DEFAULT 0,
  rating DECIMAL(3,2) NOT NULL DEFAULT 0.0 CHECK (rating >= 0 AND rating <= 5),
  era TEXT NOT NULL,
  description TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  category TEXT,
  significance TEXT,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  is_published BOOLEAN NOT NULL DEFAULT true
);

-- Stories table
CREATE TABLE public.stories (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  monument_id UUID NOT NULL REFERENCES public.monuments(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  author_name TEXT,
  image_url TEXT,
  language TEXT DEFAULT 'en',
  status contribution_status NOT NULL DEFAULT 'pending',
  rejection_reason TEXT,
  moderated_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  moderated_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Favorite monuments table
CREATE TABLE public.favorite_monuments (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  monument_id UUID NOT NULL REFERENCES public.monuments(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, monument_id)
);

-- Monument ratings table
CREATE TABLE public.monument_ratings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  monument_id UUID REFERENCES public.monuments(id) ON DELETE CASCADE NOT NULL,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  review TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE (monument_id, user_id)
);

-- ============================================================================
-- 3. ANALYTICS & TRACKING TABLES
-- ============================================================================

CREATE TABLE public.story_views (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  story_id UUID REFERENCES public.stories(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  viewed_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  language TEXT DEFAULT 'en',
  session_id TEXT
);

CREATE TABLE public.monument_views (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  monument_id UUID REFERENCES public.monuments(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  viewed_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  session_id TEXT
);

CREATE TABLE public.quiz_completions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  monument_id UUID REFERENCES public.monuments(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  score INTEGER NOT NULL,
  total_questions INTEGER NOT NULL,
  difficulty TEXT DEFAULT 'medium',
  time_taken_seconds INTEGER,
  completed_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- ============================================================================
-- 4. QUIZ MANAGEMENT TABLES
-- ============================================================================

CREATE TABLE public.quiz_templates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  monument_id UUID REFERENCES public.monuments(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  difficulty TEXT DEFAULT 'medium',
  is_active BOOLEAN DEFAULT true,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE TABLE public.quiz_questions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_template_id UUID REFERENCES public.quiz_templates(id) ON DELETE CASCADE NOT NULL,
  question TEXT NOT NULL,
  options JSONB NOT NULL,
  correct_answer INTEGER NOT NULL,
  explanation TEXT,
  order_index INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- ============================================================================
-- 5. MODERATION & ADMIN TABLES
-- ============================================================================

CREATE TABLE public.moderation_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_type TEXT NOT NULL,
  entity_id UUID NOT NULL,
  action TEXT NOT NULL,
  moderator_id UUID REFERENCES auth.users(id) ON DELETE SET NULL NOT NULL,
  reason TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE TABLE public.admin_activity_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_id UUID REFERENCES auth.users(id) ON DELETE SET NULL NOT NULL,
  action TEXT NOT NULL,
  entity_type TEXT,
  entity_id UUID,
  details JSONB,
  ip_address TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE TABLE public.reported_content (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  entity_type TEXT NOT NULL,
  entity_id UUID NOT NULL,
  reported_by UUID REFERENCES auth.users(id) ON DELETE SET NULL NOT NULL,
  reason TEXT NOT NULL,
  description TEXT,
  status TEXT DEFAULT 'pending',
  reviewed_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMP WITH TIME ZONE,
  resolution TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- ============================================================================
-- 6. INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX idx_profiles_user_id ON public.profiles(user_id);
CREATE INDEX idx_user_roles_user_id ON public.user_roles(user_id);
CREATE INDEX idx_user_roles_role ON public.user_roles(role);
CREATE INDEX idx_monuments_title ON public.monuments(title);
CREATE INDEX idx_monuments_is_published ON public.monuments(is_published);
CREATE INDEX idx_stories_monument_id ON public.stories(monument_id);
CREATE INDEX idx_stories_user_id ON public.stories(user_id);
CREATE INDEX idx_stories_status ON public.stories(status);
CREATE INDEX idx_favorite_monuments_user_id ON public.favorite_monuments(user_id);
CREATE INDEX idx_favorite_monuments_monument_id ON public.favorite_monuments(monument_id);
CREATE INDEX idx_monument_ratings_user_id ON public.monument_ratings(user_id);
CREATE INDEX idx_monument_ratings_monument_id ON public.monument_ratings(monument_id);
CREATE INDEX idx_story_views_story_id ON public.story_views(story_id);
CREATE INDEX idx_story_views_viewed_at ON public.story_views(viewed_at);
CREATE INDEX idx_monument_views_monument_id ON public.monument_views(monument_id);
CREATE INDEX idx_monument_views_viewed_at ON public.monument_views(viewed_at);
CREATE INDEX idx_quiz_completions_user_id ON public.quiz_completions(user_id);
CREATE INDEX idx_quiz_completions_monument_id ON public.quiz_completions(monument_id);
CREATE INDEX idx_quiz_completions_completed_at ON public.quiz_completions(completed_at);
CREATE INDEX idx_quiz_templates_monument_id ON public.quiz_templates(monument_id);
CREATE INDEX idx_quiz_questions_quiz_template_id ON public.quiz_questions(quiz_template_id);
CREATE INDEX idx_moderation_log_moderator_id ON public.moderation_log(moderator_id);
CREATE INDEX idx_admin_activity_log_admin_id ON public.admin_activity_log(admin_id);
CREATE INDEX idx_reported_content_status ON public.reported_content(status);

-- ============================================================================
-- 7. FUNCTIONS
-- ============================================================================

-- Function to handle new users
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (user_id, created_at, updated_at)
  VALUES (new.id, now(), now());
  
  INSERT INTO public.user_roles (user_id, role, assigned_by, created_at, updated_at)
  VALUES (new.id, 'user', new.id, now(), now());
  
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user has admin or moderator role
CREATE OR REPLACE FUNCTION public.is_admin_or_moderator(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS(
    SELECT 1 FROM public.user_roles
    WHERE user_id = $1 AND role IN ('admin', 'moderator')
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is admin
CREATE OR REPLACE FUNCTION public.is_admin(user_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS(
    SELECT 1 FROM public.user_roles
    WHERE user_id = $1 AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check for role
CREATE OR REPLACE FUNCTION public.has_role(role_check app_role)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS(
    SELECT 1 FROM public.user_roles
    WHERE user_id = auth.uid() AND role = role_check
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to update monument rating
CREATE OR REPLACE FUNCTION public.update_monument_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.monuments
  SET rating = (
    SELECT ROUND(AVG(rating), 2)
    FROM public.monument_ratings
    WHERE monument_id = NEW.monument_id
  )
  WHERE id = NEW.monument_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to update stories count
CREATE OR REPLACE FUNCTION public.update_monument_stories_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.monuments
  SET stories_count = (
    SELECT COUNT(*)
    FROM public.stories
    WHERE monument_id = NEW.monument_id AND status = 'approved'
  )
  WHERE id = NEW.monument_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 8. TRIGGERS
-- ============================================================================

-- Trigger for new user signup
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger for monument rating updates
DROP TRIGGER IF EXISTS monument_rating_updated ON public.monument_ratings;
CREATE TRIGGER monument_rating_updated
AFTER INSERT OR UPDATE OR DELETE ON public.monument_ratings
FOR EACH ROW EXECUTE FUNCTION public.update_monument_rating();

-- Trigger for monument stories count
DROP TRIGGER IF EXISTS story_status_changed ON public.stories;
CREATE TRIGGER story_status_changed
AFTER INSERT OR UPDATE ON public.stories
FOR EACH ROW EXECUTE FUNCTION public.update_monument_stories_count();

-- Timestamp triggers
DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_monuments_updated_at ON public.monuments;
CREATE TRIGGER update_monuments_updated_at
BEFORE UPDATE ON public.monuments
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_stories_updated_at ON public.stories;
CREATE TRIGGER update_stories_updated_at
BEFORE UPDATE ON public.stories
FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ============================================================================
-- 9. ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monuments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorite_monuments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monument_ratings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.story_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monument_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.moderation_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_activity_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reported_content ENABLE ROW LEVEL SECURITY;

-- Profiles: Public read, authenticated users can update own
CREATE POLICY "Everyone can view profiles"
ON public.profiles FOR SELECT
USING (true);

CREATE POLICY "Users can update own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = user_id);

-- User Roles: Only admins can view/manage
CREATE POLICY "Only admins can view user roles"
ON public.user_roles FOR SELECT
USING (public.is_admin(auth.uid()));

CREATE POLICY "Only admins can manage user roles"
ON public.user_roles FOR INSERT
WITH CHECK (public.is_admin(auth.uid()));

CREATE POLICY "Only admins can update user roles"
ON public.user_roles FOR UPDATE
USING (public.is_admin(auth.uid()));

-- Monuments: Public can view published, admins see all
CREATE POLICY "Everyone can view published monuments"
ON public.monuments FOR SELECT
USING (is_published = true OR public.is_admin(auth.uid()));

CREATE POLICY "Only admins can create monuments"
ON public.monuments FOR INSERT
WITH CHECK (public.is_admin(auth.uid()));

CREATE POLICY "Only admins can update monuments"
ON public.monuments FOR UPDATE
USING (public.is_admin(auth.uid()));

CREATE POLICY "Only admins can delete monuments"
ON public.monuments FOR DELETE
USING (public.is_admin(auth.uid()));

-- Stories: Users see published, admins see all
CREATE POLICY "Everyone can view approved stories"
ON public.stories FOR SELECT
USING (status = 'approved' OR (auth.uid() = user_id) OR public.is_admin_or_moderator(auth.uid()));

CREATE POLICY "Authenticated users can submit stories"
ON public.stories FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own pending stories"
ON public.stories FOR UPDATE
USING (auth.uid() = user_id AND status = 'pending');

CREATE POLICY "Admins and moderators can moderate stories"
ON public.stories FOR UPDATE
USING (public.is_admin_or_moderator(auth.uid()));

-- Favorite monuments
CREATE POLICY "Users can view their favorites"
ON public.favorite_monuments FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their favorites"
ON public.favorite_monuments FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their favorites"
ON public.favorite_monuments FOR DELETE
USING (auth.uid() = user_id);

-- Monument ratings
CREATE POLICY "Everyone can view ratings"
ON public.monument_ratings FOR SELECT
USING (true);

CREATE POLICY "Authenticated users can rate"
ON public.monument_ratings FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own ratings"
ON public.monument_ratings FOR UPDATE
USING (auth.uid() = user_id);

-- Story views (public tracking)
CREATE POLICY "Anyone can insert story views"
ON public.story_views FOR INSERT
WITH CHECK (true);

-- Monument views (public tracking)
CREATE POLICY "Anyone can insert monument views"
ON public.monument_views FOR INSERT
WITH CHECK (true);

-- Quiz completions (leaderboard access)
CREATE POLICY "Authenticated view quiz completions for leaderboard"
ON public.quiz_completions FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Public view quiz completions for leaderboard"
ON public.quiz_completions FOR SELECT
USING (true);

CREATE POLICY "Users can insert their own quiz completions"
ON public.quiz_completions FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Quiz templates and questions
CREATE POLICY "Everyone can view active quiz templates"
ON public.quiz_templates FOR SELECT
USING (is_active = true OR public.is_admin(auth.uid()));

CREATE POLICY "Only admins can manage quiz templates"
ON public.quiz_templates FOR INSERT
WITH CHECK (public.is_admin(auth.uid()));

CREATE POLICY "Only admins can update quiz templates"
ON public.quiz_templates FOR UPDATE
USING (public.is_admin(auth.uid()));

CREATE POLICY "Everyone can view quiz questions"
ON public.quiz_questions FOR SELECT
USING (true);

CREATE POLICY "Only admins can manage quiz questions"
ON public.quiz_questions FOR INSERT
WITH CHECK (
  public.is_admin(auth.uid())
);

-- ============================================================================
-- 10. STORAGE BUCKETS
-- ============================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('avatars', 'avatars', true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('story-images', 'story-images', true, 10485760, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('monument-images', 'monument-images', true, 10485760, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Storage policies
CREATE POLICY "Avatar images are publicly accessible"
ON storage.objects FOR SELECT
USING (bucket_id = 'avatars');

CREATE POLICY "Authenticated users can upload avatars"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
);

CREATE POLICY "Story images are publicly accessible"
ON storage.objects FOR SELECT
USING (bucket_id = 'story-images');

CREATE POLICY "Authenticated users can upload story images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'story-images' AND
  auth.role() = 'authenticated'
);

CREATE POLICY "Monument images are publicly accessible"
ON storage.objects FOR SELECT
USING (bucket_id = 'monument-images');

CREATE POLICY "Only admins can upload monument images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'monument-images' AND
  public.is_admin(auth.uid())
);

-- ============================================================================
-- MIGRATION COMPLETE
-- ============================================================================
```

### Step 1.3: Apply Leaderboard Fix Migration

**In Supabase Dashboard:**
1. Go to **SQL Editor** → Click **New Query** (new tab)
2. Copy the script below and paste into editor
3. Click **RUN**
4. Verify: No errors

**LEADERBOARD FIX SCRIPT:**

```sql
-- ============================================================================
-- Migration: Fix Quiz Leaderboard Data Access
-- Created: 2026-02-11
-- ============================================================================

-- Update RLS Policies to Allow Leaderboard Access
DROP POLICY IF EXISTS "Users can view their own quiz completions" ON public.quiz_completions;

CREATE POLICY "Authenticated users can view quiz completions for leaderboard"
ON public.quiz_completions FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Anonymous users can view quiz completions for leaderboard"
ON public.quiz_completions FOR SELECT
USING (true);

DROP POLICY IF EXISTS "Users can insert their own quiz completions" ON public.quiz_completions;

CREATE POLICY "Users can insert their own quiz completions"
ON public.quiz_completions FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

-- Allow public access to profiles for display purposes
DROP POLICY IF EXISTS "Users can view profiles" ON public.profiles;

CREATE POLICY "Everyone can view profiles"
ON public.profiles FOR SELECT
USING (true);

-- Add missing columns if they don't exist
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'quiz_completions' AND column_name = 'time_taken_seconds'
  ) THEN
    ALTER TABLE public.quiz_completions ADD COLUMN time_taken_seconds INTEGER;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'profiles' AND column_name = 'display_name'
  ) THEN
    ALTER TABLE public.profiles ADD COLUMN display_name TEXT;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'profiles' AND column_name = 'avatar_url'
  ) THEN
    ALTER TABLE public.profiles ADD COLUMN avatar_url TEXT;
  END IF;
END $$;

-- Create Leaderboard Views
DROP VIEW IF EXISTS public.leaderboard_by_monument CASCADE;
DROP VIEW IF EXISTS public.leaderboard_all_time CASCADE;
DROP VIEW IF EXISTS public.leaderboard_view CASCADE;

-- All-time leaderboard
CREATE VIEW public.leaderboard_all_time AS
SELECT
  qc.user_id,
  COALESCE(p.display_name, au.email, 'Anonymous') as user_name,
  au.email as user_email,
  ROUND(AVG((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100)::numeric, 2) as average_score,
  COUNT(*) as total_attempts,
  MAX(ROUND(((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100)::numeric, 2)) as highest_score,
  MAX(qc.completed_at) as last_completed_at,
  ROW_NUMBER() OVER (ORDER BY AVG((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100) DESC) as rank
FROM public.quiz_completions qc
LEFT JOIN public.profiles p ON qc.user_id = p.user_id
LEFT JOIN auth.users au ON qc.user_id = au.id
WHERE qc.total_questions > 0
GROUP BY qc.user_id, p.display_name, au.email;

-- By-monument leaderboard
CREATE VIEW public.leaderboard_by_monument AS
SELECT
  qc.monument_id,
  m.title as monument_title,
  qc.user_id,
  COALESCE(p.display_name, au.email, 'Anonymous') as user_name,
  au.email as user_email,
  ROUND(AVG((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100)::numeric, 2) as average_score,
  COUNT(*) as total_attempts,
  MAX(ROUND(((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100)::numeric, 2)) as highest_score,
  MAX(qc.completed_at) as last_completed_at,
  ROW_NUMBER() OVER (PARTITION BY qc.monument_id ORDER BY AVG((qc.score::numeric / NULLIF(qc.total_questions, 0)) * 100) DESC) as rank
FROM public.quiz_completions qc
LEFT JOIN public.monuments m ON qc.monument_id = m.id
LEFT JOIN public.profiles p ON qc.user_id = p.user_id
LEFT JOIN auth.users au ON qc.user_id = au.id
WHERE qc.total_questions > 0
GROUP BY qc.monument_id, m.title, qc.user_id, p.display_name, au.email;

-- Unified leaderboard view
CREATE VIEW public.leaderboard_view AS
SELECT
  qc.user_id,
  COALESCE(p.display_name, au.email, 'Anonymous') as user_name,
  au.email as user_email,
  m.id as monument_id,
  m.title as monument_title,
  ROUND(AVG((qc.score::numeric / qc.total_questions) * 100)::numeric, 2) as average_score,
  COUNT(*) as total_attempts,
  MAX(ROUND(((qc.score::numeric / qc.total_questions) * 100)::numeric, 2)) as highest_score,
  MAX(qc.completed_at) as last_completed_at
FROM public.quiz_completions qc
LEFT JOIN public.monuments m ON qc.monument_id = m.id
LEFT JOIN public.profiles p ON qc.user_id = p.user_id
LEFT JOIN auth.users au ON qc.user_id = au.id
GROUP BY qc.user_id, p.display_name, au.email, m.id, m.title;

-- Grant permissions on views
GRANT SELECT ON public.leaderboard_view TO anon;
GRANT SELECT ON public.leaderboard_view TO authenticated;
GRANT SELECT ON public.leaderboard_all_time TO anon;
GRANT SELECT ON public.leaderboard_all_time TO authenticated;
GRANT SELECT ON public.leaderboard_by_monument TO anon;
GRANT SELECT ON public.leaderboard_by_monument TO authenticated;

-- Create performance indexes
CREATE INDEX IF NOT EXISTS idx_quiz_completions_user_id ON public.quiz_completions(user_id);
CREATE INDEX IF NOT EXISTS idx_quiz_completions_monument_id ON public.quiz_completions(monument_id);
CREATE INDEX IF NOT EXISTS idx_quiz_completions_completed_at ON public.quiz_completions(completed_at DESC);
CREATE INDEX IF NOT EXISTS idx_quiz_completions_score ON public.quiz_completions(score, total_questions);
CREATE INDEX IF NOT EXISTS idx_profiles_user_id ON public.profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_profiles_display_name ON public.profiles(display_name);
CREATE INDEX IF NOT EXISTS idx_monuments_title ON public.monuments(title);

-- Ensure all quiz completion users have profile entries
INSERT INTO public.profiles (user_id, display_name, created_at, updated_at)
SELECT DISTINCT qc.user_id, NULL, NOW(), NOW()
FROM public.quiz_completions qc
LEFT JOIN public.profiles p ON qc.user_id = p.user_id
WHERE p.id IS NULL
ON CONFLICT DO NOTHING;

-- ============================================================================
-- LEADERBOARD MIGRATION COMPLETE
-- ============================================================================
```

---

## PHASE 2: ADMIN USER SETUP (5 minutes)

### Step 2.1: Create Admin User

**Option A: Via App Registration**
1. Go to your app at `http://localhost:5173` (or your deployed URL)
2. Click "Sign Up"
3. Register with your admin email
4. Verify email (check Supabase Auth settings if needed)
5. Note the user UUID that appears in your browser console

**Option B: Via Supabase Dashboard**
1. Go to **Authentication** → **Users**
2. Click **Add User**
3. Enter email and password
4. Copy the generated **User ID**

### Step 2.2: Assign Admin Role

**In Supabase Dashboard SQL Editor:**

```sql
-- Replace 'YOUR_USER_UUID_HERE' with your actual UUID
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('YOUR_USER_UUID_HERE', 'admin', 'YOUR_USER_UUID_HERE')
ON CONFLICT (user_id, role) DO NOTHING;

-- Verify the role was assigned
SELECT ur.user_id, ur.role, au.email
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE ur.user_id = 'YOUR_USER_UUID_HERE';
```

---

## PHASE 3: ENVIRONMENT CONFIGURATION (5 minutes)

### Step 3.1: Create .env File

In your project root, create or update `.env`:

```env
# Supabase Configuration
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_ANON_KEY_HERE

# Edge Functions Configuration (for AI features)
VITE_LOVABLE_API_KEY=your_lovable_api_key_here
VITE_GOOGLE_TTS_API_KEY=your_google_tts_api_key_here
```

**Get Your Keys:**

1. **Supabase URL & Key:**
   - Go to Supabase Dashboard → **Project Settings** → **API**
   - Copy `Project URL` → `VITE_SUPABASE_URL`
   - Copy `anon public` key → `VITE_SUPABASE_PUBLISHABLE_KEY`

2. **LOVABLE_API_KEY:**
   - Go to Lovable dashboard → Account settings → API Keys
   - Create new key if needed
   - Copy it

3. **GOOGLE_TTS_API_KEY:**
   - Go to Google Cloud Console
   - Create service account or get API key
   - Copy it

### Step 3.2: Update Client Configuration

**File: `src/integrations/supabase/client.ts`**

Verify it looks like this:

```typescript
import { createClient } from '@supabase/supabase-js';
import type { Database } from './types';

const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_PUBLISHABLE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

export const supabase = createClient<Database>(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: {
    storage: localStorage,
    persistSession: true,
    autoRefreshToken: true,
  }
});
```

---

## PHASE 4: EDGE FUNCTIONS DEPLOYMENT (10 minutes)

### Step 4.1: Install Supabase CLI

```bash
# macOS / Linux
brew install supabase/tap/supabase

# Windows (or use npm)
npm install -g supabase

# Verify installation
supabase --version
```

### Step 4.2: Deploy Edge Functions

```bash
# Navigate to your project directory
cd /home/bmm/Documents/manu/Project2

# Login to Supabase (one time)
supabase login

# Link to your new project
supabase link --project-ref YOUR_NEW_PROJECT_REF

# Deploy all three functions
supabase functions deploy generate-quiz
supabase functions deploy summarize-text
supabase functions deploy text-to-speech
```

**Replace `YOUR_NEW_PROJECT_REF`** with your actual project reference (found in Supabase URL: `https://YOUR_PROJECT_REF.supabase.co`)

### Step 4.3: Configure Edge Function Secrets

**In Supabase Dashboard:**

1. Go to **Edge Functions** → **Secrets**
2. Add these secrets:

```
LOVABLE_API_KEY = your_lovable_api_key
GOOGLE_TTS_API_KEY = your_google_tts_api_key
```

### Edge Functions Overview

| Function | Purpose | API Key Required | Input | Output |
|----------|---------|------------------|-------|--------|
| **generate-quiz** | Creates quiz questions from monument text using AI | LOVABLE_API_KEY | `monumentText`, `difficulty`, `questionCount` | Array of questions with options & answers |
| **summarize-text** | Summarizes long text about monuments | LOVABLE_API_KEY | `text`, `length` | Summarized text |
| **text-to-speech** | Converts text to audio (English & Kannada) | GOOGLE_TTS_API_KEY | `text`, `language` | Base64 audio content (MP3) |

---

## PHASE 5: VERIFICATION & TESTING (5 minutes)

### Step 5.1: Database Verification

**Run in Supabase SQL Editor:**

```sql
-- 1. Verify all tables exist
SELECT COUNT(*) as table_count
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';

-- Should return: 14 (13 tables + quiz_templates, quiz_questions, moderation_log, admin_activity_log, reported_content)

-- 2. Verify views exist
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name LIKE 'leaderboard%';

-- 3. Verify functions exist
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

-- 4. Check RLS is enabled on core tables
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('monuments', 'stories', 'profiles', 'quiz_completions')
ORDER BY tablename;

-- All tables should show: rowsecurity = true
```

### Step 5.2: User Role Verification

```sql
-- Check your admin role
SELECT ur.user_id, ur.role, au.email, ur.created_at
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE ur.role = 'admin'
LIMIT 5;
```

### Step 5.3: Local App Testing

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Test in browser:
# 1. Navigate to http://localhost:5173
# 2. Sign up or log in
# 3. Go to /admin page (should work if you have admin role)
# 4. Try to create a monument
# 5. Access leaderboard at `/quizzes`
```

### Step 5.4: Edge Functions Testing

**Test in Browser Console:**

```javascript
// Test generate-quiz function
const response = await fetch(
  `https://YOUR_PROJECT_REF.supabase.co/functions/v1/generate-quiz`,
  {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer YOUR_ANON_KEY`
    },
    body: JSON.stringify({
      monumentText: 'The Taj Mahal is a white marble mausoleum built in the 17th century by Mughal Emperor Shah Jahan.',
      difficulty: 'medium',
      questionCount: 3
    })
  }
);
const data = await response.json();
console.log(data);
```

---

## 📋 COMPLETE CHECKLIST

- [ ] **Database Setup**
  - [ ] Created new Supabase project
  - [ ] Ran complete migration script (20251228000000_complete_migration.sql)
  - [ ] Ran leaderboard fix script (20260211_fix_leaderboard.sql)
  - [ ] Created admin user
  - [ ] Assigned admin role via SQL

- [ ] **Environment Configuration**
  - [ ] Created `.env` file with Supabase keys
  - [ ] Verified Supabase client configuration
  - [ ] Added LOVABLE_API_KEY (if using AI functions)
  - [ ] Added GOOGLE_TTS_API_KEY (if using text-to-speech)

- [ ] **Edge Functions**
  - [ ] Installed Supabase CLI
  - [ ] Logged in to Supabase
  - [ ] Linked project
  - [ ] Deployed generate-quiz function
  - [ ] Deployed summarize-text function
  - [ ] Deployed text-to-speech function
  - [ ] Added secrets to edge functions

- [ ] **Testing & Verification**
  - [ ] Ran database verification queries
  - [ ] Checked admin role assignment
  - [ ] Tested local app startup
  - [ ] Verified leaderboard views exist
  - [ ] Tested edge functions (optional)

---

## 🆘 TROUBLESHOOTING

### "Column already exists" Error
**Solution:** This migration is idempotent - run it anyway. If you see this, previous migration partially ran. Check the error and skip that section.

### Admin Page Not Accessible
```sql
-- Verify your user has admin role
SELECT ur.* FROM public.user_roles ur
WHERE ur.user_id = 'YOUR_USER_ID' AND ur.role = 'admin';

-- If empty, assign admin role again:
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('YOUR_USER_ID', 'admin', 'YOUR_USER_ID')
ON CONFLICT (user_id, role) DO NOTHING;
```

### Leaderboard Shows No Data
```sql
-- Check if quiz_completions table has data
SELECT COUNT(*) FROM public.quiz_completions;

-- Check if leaderboard views exist
SELECT * FROM public.leaderboard_all_time LIMIT 5;
```

### Edge Functions Not Working
1. Verify secrets are set in Supabase Dashboard → Edge Functions → Secrets
2. Check function logs: **Edge Functions** → Click function → **Logs**
3. Ensure API keys are valid and not expired

---

## 📚 QUICK REFERENCE

**Key SQL Queries:**

```sql
-- Make user an admin
INSERT INTO user_roles (user_id, role, assigned_by) VALUES ('UUID', 'admin', 'UUID');

-- View all users and roles
SELECT au.email, array_agg(ur.role) as roles
FROM auth.users au
LEFT JOIN user_roles ur ON au.id = ur.user_id
GROUP BY au.email;

-- View pending stories
SELECT s.*, m.title, p.display_name
FROM stories s
JOIN monuments m ON s.monument_id = m.id
JOIN profiles p ON s.user_id = p.user_id
WHERE s.status = 'pending';

-- Get leaderboard
SELECT * FROM public.leaderboard_all_time LIMIT 50;
```

**Useful Links:**
- Supabase Dashboard: https://app.supabase.com
- Project SQL Editor: https://app.supabase.com/project/YOUR_PROJECT_REF/sql/new
- Edge Functions: https://app.supabase.com/project/YOUR_PROJECT_REF/functions
- API Documentation: https://supabase.com/docs

---

**Total Setup Time: ~30-45 minutes**
**Done! Your database is ready to use.** 🎉
