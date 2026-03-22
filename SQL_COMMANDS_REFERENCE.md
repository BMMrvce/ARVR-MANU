# 📚 SQL COMMANDS REFERENCE
## Copy-Paste SQL for Common Tasks

---

## 🔐 USER & ROLE MANAGEMENT

### Make User Admin

```sql
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('USER_UUID_HERE', 'admin', 'USER_UUID_HERE')
ON CONFLICT (user_id, role) DO NOTHING;
```

### Make User Moderator

```sql
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('USER_UUID_HERE', 'moderator', 'YOUR_ADMIN_UUID')
ON CONFLICT (user_id, role) DO NOTHING;
```

### View All Users & Their Roles

```sql
SELECT 
  au.email,
  au.created_at as signup_date,
  array_agg(ur.role) as roles,
  array_agg(ur.created_at ORDER BY ur.created_at) as role_dates
FROM auth.users au
LEFT JOIN public.user_roles ur ON au.id = ur.user_id
GROUP BY au.email, au.created_at
ORDER BY au.created_at DESC;
```

### View Specific User's Roles

```sql
SELECT ur.user_id, ur.role, ur.created_at, au.email
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE au.email = 'user@example.com';
```

### Remove User Role

```sql
DELETE FROM public.user_roles
WHERE user_id = 'USER_UUID_HERE' AND role = 'admin';
```

### List All Admins

```sql
SELECT au.email, ur.created_at
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE ur.role = 'admin'
ORDER BY ur.created_at DESC;
```

### Count Users by Role

```sql
SELECT 
  role,
  COUNT(*) as count
FROM public.user_roles
GROUP BY role
ORDER BY count DESC;
```

---

## 🏛️ MONUMENT MANAGEMENT

### Add Monument (Admin)

```sql
INSERT INTO public.monuments (
  title, 
  location, 
  era, 
  description, 
  image_url, 
  category,
  significance,
  latitude,
  longitude,
  created_by,
  is_published
)
VALUES (
  'Monument Name',
  'City, Country',
  '15th Century',
  'Beautiful description of the monument...',
  'https://example.com/image.jpg',
  'Religious',
  'Historical Significance',
  13.3589,
  74.1193,
  'YOUR_ADMIN_UUID',
  true
);
```

### Update Monument

```sql
UPDATE public.monuments
SET 
  title = 'New Title',
  description = 'Updated description',
  rating = 4.5,
  updated_at = now()
WHERE id = 'MONUMENT_UUID_HERE';
```

### Publish/Unpublish Monument

```sql
-- Publish
UPDATE public.monuments
SET is_published = true
WHERE id = 'MONUMENT_UUID_HERE';

-- Unpublish
UPDATE public.monuments
SET is_published = false
WHERE id = 'MONUMENT_UUID_HERE';
```

### View All Monuments

```sql
SELECT 
  id,
  title,
  location,
  era,
  rating,
  stories_count,
  is_published,
  created_at
FROM public.monuments
ORDER BY created_at DESC;
```

### View Only Published Monuments

```sql
SELECT 
  id,
  title,
  location,
  rating,
  stories_count
FROM public.monuments
WHERE is_published = true
ORDER BY rating DESC;
```

### Delete Monument (Admin Only)

```sql
DELETE FROM public.monuments
WHERE id = 'MONUMENT_UUID_HERE';
```

### Get Monument by ID

```sql
SELECT *
FROM public.monuments
WHERE id = 'MONUMENT_UUID_HERE';
```

### Search Monuments

```sql
SELECT 
  id,
  title,
  location,
  rating
FROM public.monuments
WHERE title ILIKE '%taj%' OR description ILIKE '%taj%'
AND is_published = true;
```

---

## 📖 STORY MANAGEMENT

### View All Stories (with Status)

```sql
SELECT 
  s.id,
  s.title,
  m.title as monument,
  p.display_name as author,
  s.status,
  s.created_at
FROM public.stories s
JOIN public.monuments m ON s.monument_id = m.id
JOIN public.profiles p ON s.user_id = p.user_id
ORDER BY s.created_at DESC;
```

### View Pending Stories (for Moderation)

```sql
SELECT 
  s.id,
  s.title,
  s.content,
  m.title as monument,
  p.display_name as author,
  s.created_at
FROM public.stories s
JOIN public.monuments m ON s.monument_id = m.id
JOIN public.profiles p ON s.user_id = p.user_id
WHERE s.status = 'pending'
ORDER BY s.created_at ASC;
```

### Approve Story (Moderator)

```sql
UPDATE public.stories
SET 
  status = 'approved',
  moderated_by = 'YOUR_USER_UUID',
  moderated_at = now()
WHERE id = 'STORY_UUID_HERE';
```

### Reject Story (Moderator)

```sql
UPDATE public.stories
SET 
  status = 'rejected',
  rejection_reason = 'Does not meet content guidelines',
  moderated_by = 'YOUR_USER_UUID',
  moderated_at = now()
WHERE id = 'STORY_UUID_HERE';
```

### View User's Stories

```sql
SELECT 
  s.id,
  s.title,
  s.status,
  m.title as monument,
  s.created_at
FROM public.stories s
JOIN public.monuments m ON s.monument_id = m.id
WHERE s.user_id = 'USER_UUID_HERE'
ORDER BY s.created_at DESC;
```

### Count Approved Stories per Monument

```sql
SELECT 
  m.id,
  m.title,
  COUNT(s.id) as approved_stories
FROM public.monuments m
LEFT JOIN public.stories s ON m.id = s.monument_id AND s.status = 'approved'
GROUP BY m.id, m.title
ORDER BY approved_stories DESC;
```

---

## ⭐ RATINGS & FAVORITES

### View Monument Ratings

```sql
SELECT 
  m.title,
  ROUND(AVG(mr.rating), 2) as avg_rating,
  COUNT(mr.id) as total_ratings,
  MIN(mr.rating) as min_rating,
  MAX(mr.rating) as max_rating
FROM public.monument_ratings mr
JOIN public.monuments m ON mr.monument_id = m.id
GROUP BY m.id, m.title
ORDER BY avg_rating DESC;
```

### View User's Ratings

```sql
SELECT 
  m.title,
  mr.rating,
  mr.review,
  mr.created_at
FROM public.monument_ratings mr
JOIN public.monuments m ON mr.monument_id = m.id
WHERE mr.user_id = 'USER_UUID_HERE'
ORDER BY mr.created_at DESC;
```

### View User's Favorite Monuments

```sql
SELECT 
  m.id,
  m.title,
  m.location,
  m.rating,
  fm.created_at as favorited_at
FROM public.favorite_monuments fm
JOIN public.monuments m ON fm.monument_id = m.id
WHERE fm.user_id = 'USER_UUID_HERE'
ORDER BY fm.created_at DESC;
```

### Count Favorites per Monument

```sql
SELECT 
  m.title,
  COUNT(fm.id) as favorite_count
FROM public.monuments m
LEFT JOIN public.favorite_monuments fm ON m.id = fm.monument_id
GROUP BY m.id, m.title
ORDER BY favorite_count DESC;
```

---

## 🎯 QUIZ MANAGEMENT

### Create Quiz Template (Admin)

```sql
INSERT INTO public.quiz_templates (
  monument_id,
  title,
  description,
  difficulty,
  created_by,
  is_active
)
VALUES (
  'MONUMENT_UUID_HERE',
  'Taj Mahal History Quiz',
  'Test your knowledge about the Taj Mahal',
  'medium',
  'YOUR_ADMIN_UUID',
  true
)
RETURNING id;
```

### Add Quiz Questions

```sql
INSERT INTO public.quiz_questions (
  quiz_template_id,
  question,
  options,
  correct_answer,
  explanation,
  order_index
)
VALUES (
  'QUIZ_TEMPLATE_UUID',
  'When was the Taj Mahal built?',
  '["1530", "1632", "1730", "1830"]'::jsonb,
  1,
  'The Taj Mahal was constructed between 1632-1653',
  1
);
```

### View Quiz Details

```sql
SELECT 
  qt.id as quiz_id,
  qt.title,
  m.title as monument,
  qt.difficulty,
  COUNT(qq.id) as question_count
FROM public.quiz_templates qt
JOIN public.monuments m ON qt.monument_id = m.id
LEFT JOIN public.quiz_questions qq ON qt.id = qq.quiz_template_id
GROUP BY qt.id, qt.title, m.title, qt.difficulty
ORDER BY qt.created_at DESC;
```

### View Quiz Questions

```sql
SELECT 
  question,
  options,
  correct_answer,
  explanation,
  order_index
FROM public.quiz_questions
WHERE quiz_template_id = 'QUIZ_TEMPLATE_UUID'
ORDER BY order_index;
```

### Delete Quiz

```sql
DELETE FROM public.quiz_templates
WHERE id = 'QUIZ_TEMPLATE_UUID';
-- Cascades to quiz_questions automatically
```

---

## 🏆 LEADERBOARD & ANALYTICS

### Get All-Time Leaderboard

```sql
SELECT * FROM public.leaderboard_all_time
ORDER BY average_score DESC
LIMIT 50;
```

### Get Leaderboard by Monument

```sql
SELECT 
  monument_title,
  user_name,
  average_score,
  total_attempts,
  highest_score
FROM public.leaderboard_by_monument
WHERE monument_title = 'Monument Name'
ORDER BY average_score DESC
LIMIT 20;
```

### View User's Quiz Results

```sql
SELECT 
  m.title as monument,
  qc.score,
  qc.total_questions,
  ROUND((qc.score::numeric / qc.total_questions) * 100, 2) as percentage,
  qc.difficulty,
  qc.time_taken_seconds,
  qc.completed_at
FROM public.quiz_completions qc
JOIN public.monuments m ON qc.monument_id = m.id
WHERE qc.user_id = 'USER_UUID_HERE'
ORDER BY qc.completed_at DESC;
```

### Get User's Quiz Statistics

```sql
SELECT 
  COUNT(*) as total_attempts,
  ROUND(AVG((score::numeric / total_questions) * 100), 2) as average_score,
  MAX(ROUND(((score::numeric / total_questions) * 100), 2)) as highest_score,
  MIN(ROUND(((score::numeric / total_questions) * 100), 2)) as lowest_score
FROM public.quiz_completions
WHERE user_id = 'USER_UUID_HERE';
```

### Monument Popularity (by views)

```sql
SELECT 
  m.id,
  m.title,
  COUNT(mv.id) as total_views
FROM public.monuments m
LEFT JOIN public.monument_views mv ON m.id = mv.monument_id
GROUP BY m.id, m.title
ORDER BY total_views DESC;
```

### Story Views Analytics

```sql
SELECT 
  s.title,
  m.title as monument,
  COUNT(sv.id) as total_views
FROM public.stories s
LEFT JOIN public.story_views sv ON s.id = sv.story_id
JOIN public.monuments m ON s.monument_id = m.id
WHERE s.status = 'approved'
GROUP BY s.id, s.title, m.title
ORDER BY total_views DESC;
```

### Daily Activity Stats

```sql
SELECT 
  DATE(created_at) as date,
  COUNT(*) as new_stories
FROM public.stories
WHERE status = 'approved'
AND created_at > now() - interval '30 days'
GROUP BY DATE(created_at)
ORDER BY date DESC;
```

---

## 📋 MODERATION & REPORTING

### View Reported Content

```sql
SELECT 
  rc.id,
  rc.entity_type,
  rc.reason,
  rc.description,
  rc.status,
  p.display_name as reported_by,
  rc.created_at
FROM public.reported_content rc
JOIN public.profiles p ON rc.reported_by = p.user_id
WHERE rc.status = 'pending'
ORDER BY rc.created_at ASC;
```

### Mark Report as Reviewed

```sql
UPDATE public.reported_content
SET 
  status = 'reviewed',
  reviewed_by = 'YOUR_USER_UUID',
  reviewed_at = now(),
  resolution = 'Content removed for violating guidelines'
WHERE id = 'REPORT_UUID_HERE';
```

### View Moderation History

```sql
SELECT 
  ml.entity_type,
  ml.action,
  p.display_name as moderator,
  ml.reason,
  ml.created_at
FROM public.moderation_log ml
JOIN public.profiles p ON ml.moderator_id = p.user_id
ORDER BY ml.created_at DESC
LIMIT 50;
```

### View Admin Activity Log

```sql
SELECT 
  aal.action,
  aal.entity_type,
  p.display_name as admin,
  aal.created_at,
  aal.details
FROM public.admin_activity_log aal
JOIN public.profiles p ON aal.admin_id = p.user_id
ORDER BY aal.created_at DESC
LIMIT 100;
```

---

## 🗑️ DATA MAINTENANCE

### Delete All Quiz Attempts (if Needed)

```sql
DELETE FROM public.quiz_completions;
```

### Remove Spam Stories

```sql
-- From specific user
DELETE FROM public.stories
WHERE user_id = 'SPAM_USER_UUID';

-- Manually delete specific story
DELETE FROM public.stories
WHERE id = 'STORY_UUID_HERE';
```

### Remove User Data (GDPR)

```sql
-- This will cascade and delete most data
DELETE FROM auth.users
WHERE id = 'USER_UUID_HERE';
```

### Clear Old Views (Keep Only Recent)

```sql
DELETE FROM public.story_views
WHERE viewed_at < now() - interval '90 days';

DELETE FROM public.monument_views
WHERE viewed_at < now() - interval '90 days';
```

---

## ✅ VERIFICATION QUERIES

### Database Health Check

```sql
-- Check all tables
SELECT COUNT(*) as total_tables
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- Check RLS enabled
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- Check functions
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

-- Check indexes
SELECT schemaname, tablename, indexname
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
```

### Data Integrity Check

```sql
-- Check for orphaned stories (stories without monuments)
SELECT COUNT(*) FROM public.stories
WHERE monument_id NOT IN (SELECT id FROM public.monuments);

-- Check for orphaned ratings
SELECT COUNT(*) FROM public.monument_ratings
WHERE user_id NOT IN (SELECT id FROM auth.users);

-- Check for orphaned favorites
SELECT COUNT(*) FROM public.favorite_monuments
WHERE monument_id NOT IN (SELECT id FROM public.monuments);
```

### Quick Stats

```sql
SELECT 
  (SELECT COUNT(*) FROM auth.users) as total_users,
  (SELECT COUNT(*) FROM public.monuments) as total_monuments,
  (SELECT COUNT(*) FROM public.stories) as total_stories,
  (SELECT COUNT(*) FROM public.stories WHERE status = 'pending') as pending_stories,
  (SELECT COUNT(*) FROM public.quiz_completions) as total_quiz_completions,
  (SELECT COUNT(*) FROM public.reported_content WHERE status = 'pending') as pending_reports;
```

---

## 🎯 USEFUL PATTERNS

### Find User by Email & Get Info

```sql
SELECT 
  au.id,
  au.email,
  p.display_name,
  p.bio,
  array_agg(ur.role) as roles,
  (SELECT COUNT(*) FROM stories WHERE user_id = au.id) as story_count,
  (SELECT COUNT(*) FROM favorite_monuments WHERE user_id = au.id) as favorite_count
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.user_id
LEFT JOIN public.user_roles ur ON au.id = ur.user_id
WHERE au.email = 'user@example.com'
GROUP BY au.id, au.email, p.display_name, p.bio;
```

### Get Monument with Full Stats

```sql
SELECT 
  m.*,
  COUNT(DISTINCT s.id) as approved_stories,
  COUNT(DISTINCT fm.id) as favorite_count,
  COUNT(DISTINCT mr.user_id) as rating_count,
  COUNT(DISTINCT mv.id) as total_views
FROM public.monuments m
LEFT JOIN public.stories s ON m.id = s.monument_id AND s.status = 'approved'
LEFT JOIN public.favorite_monuments fm ON m.id = fm.monument_id
LEFT JOIN public.monument_ratings mr ON m.id = mr.monument_id
LEFT JOIN public.monument_views mv ON m.id = mv.monument_id
WHERE m.id = 'MONUMENT_UUID_HERE'
GROUP BY m.id;
```

### Bulk Update Display Names from Email

```sql
UPDATE public.profiles
SET display_name = split_part(au.email, '@', 1)
FROM auth.users au
WHERE profiles.user_id = au.id AND profiles.display_name IS NULL;
```

---

**Need Help?** Refer to COMPLETE_DB_MIGRATION_GUIDE.md for detailed explanations.
