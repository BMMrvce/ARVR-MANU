# ⚡ QUICK MIGRATION CHECKLIST
## Copy-Paste Setup Steps (30 minutes)

---

## 🟢 STEP 1: Create New Supabase Project (5 min)

- [ ] Go to https://app.supabase.com
- [ ] Click **New project**
- [ ] Enter project name: `YOUR_PROJECT_NAME`
- [ ] Save database password (you'll need it)
- [ ] Select region closest to you
- [ ] Wait for project to initialize (2-3 min)
- [ ] Copy **Project URL**: `https://YOUR_PROJECT_REF.supabase.co`
- [ ] Copy **Anon Key**: Paste from API section

**Your New Project Details:**
```
PROJECT_REF: 
SUPABASE_URL: https://YOUR_PROJECT_REF.supabase.co
ANON_KEY: 
PROJECT_ID: 
```

---

## 🟢 STEP 2: Run Database Migrations (10 min)

### 2a. Core Database Schema

**In Supabase Dashboard → SQL Editor:**

1. Click **New query**
2. Copy/paste **ENTIRE** core migration script from COMPLETE_DB_MIGRATION_GUIDE.md (lines 200-800)
3. Click **RUN**
4. Wait 30 seconds
5. ✅ Should complete with no errors

**Database verification:**

```sql
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';
-- Should return: 14-16
```

### 2b. Leaderboard Fix

1. Click **New query**
2. Copy/paste entire leaderboard script from COMPLETE_DB_MIGRATION_GUIDE.md (lines 850-1000)
3. Click **RUN**
4. ✅ Should complete with no errors

**Verify leaderboard views:**

```sql
SELECT table_name FROM information_schema.views 
WHERE table_schema = 'public' AND table_name LIKE 'leaderboard%';
-- Should show 3 views
```

---

## 🟢 STEP 3: Create & Configure Admin User (5 min)

### 3a. Create User

**Option A - Via Sign Up:**
- [ ] Go to http://localhost:5173/auth
- [ ] Click Sign Up
- [ ] Register with your email
- [ ] Verify email (if prompted)
- [ ] Note the UUID in browser console

**Option B - Via Supabase:**
- [ ] Go to Supabase → Authentication → Users
- [ ] Click + Add User
- [ ] Enter email & password
- [ ] Copy User ID

**Your Admin UUID:**
```
YOUR_USER_ID = 
YOUR_EMAIL = 
```

### 3b. Assign Admin Role

**Run in SQL Editor:**

```sql
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('YOUR_USER_ID_HERE', 'admin', 'YOUR_USER_ID_HERE')
ON CONFLICT (user_id, role) DO NOTHING;

-- Verify
SELECT ur.user_id, ur.role, au.email
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE ur.user_id = 'YOUR_USER_ID_HERE';
```

---

## 🟢 STEP 4: Environment Setup (3 min)

### 4a. Create/Update .env File

**File: `/home/bmm/Documents/manu/Project2/.env`**

```env
# Required
VITE_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=YOUR_ANON_KEY

# Optional (for AI features)
VITE_LOVABLE_API_KEY=your_lovable_key
VITE_GOOGLE_TTS_API_KEY=your_google_tts_key
```

**Your Values:**
```
PROJECT_REF = 
SUPABASE_URL = https://____.supabase.co
ANON_KEY = 
LOVABLE_API_KEY = 
GOOGLE_TTS_API_KEY = 
```

### 4b. Verify Client Config

File: `src/integrations/supabase/client.ts` should have:

```typescript
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_PUBLISHABLE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;
```

✅ If not, update it.

---

## 🟢 STEP 5: Deploy Edge Functions (5 min)

### 5a. Install & Login (first time only)

```bash
# Install CLI
npm install -g supabase

# Login to your Supabase account
supabase login
```

### 5b. Link Project

```bash
cd /home/bmm/Documents/manu/Project2

# Link to your new project
supabase link --project-ref YOUR_NEW_PROJECT_REF
```

### 5c. Deploy Functions

```bash
# Deploy all three functions
supabase functions deploy generate-quiz
supabase functions deploy summarize-text  
supabase functions deploy text-to-speech
```

**Expected Output:**
```
✓ Function deployed successfully: generate-quiz
✓ Function deployed successfully: summarize-text
✓ Function deployed successfully: text-to-speech
```

### 5d. Add Secrets

**Go to Supabase Dashboard → Edge Functions → Secrets**

Add two secrets:

```
Name: LOVABLE_API_KEY
Value: your_api_key

Name: GOOGLE_TTS_API_KEY
Value: your_api_key
```

---

## 🟢 STEP 6: Test Everything (5 min)

### 6a. Start App

```bash
cd /home/bmm/Documents/manu/Project2
npm run dev
```

### 6b. Browser Tests

1. **Sign in:**
   - Go to http://localhost:5173
   - Sign in with your admin email

2. **Check Admin Access:**
   - Navigate to http://localhost:5173/admin
   - Should load admin dashboard
   - If 403 error → check admin role was assigned

3. **Check Leaderboard:**
   - Go to http://localhost:5173/quizzes
   - Should load (may be empty if no quiz completions yet)

### 6c. Database Verification

**Run in SQL Editor:**

```sql
-- Check user roles
SELECT ur.user_id, ur.role, au.email
FROM public.user_roles ur
JOIN auth.users au ON ur.user_id = au.id
WHERE ur.role = 'admin'
LIMIT 1;

-- Check tables
SELECT COUNT(*) as table_count
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE';

-- Check leaderboard views
SELECT COUNT(*) as view_count
FROM information_schema.views
WHERE table_schema = 'public' AND table_name LIKE 'leaderboard%';
```

---

## ✅ FINAL VERIFICATION CHECKLIST

- [ ] New Supabase project created
- [ ] Core migration script ran successfully
- [ ] Leaderboard migration ran successfully
- [ ] Admin user created
- [ ] Admin role assigned via SQL
- [ ] .env file created with correct keys
- [ ] Edge functions deployed (3 functions)
- [ ] Edge function secrets added
- [ ] App starts without errors (`npm run dev`)
- [ ] Can access admin page (`/admin`)
- [ ] Can access leaderboard (`/quizzes`)
- [ ] Database verification queries ran successfully

---

## 🆘 COMMON ISSUES & FIXES

### Issue: "Column already exists"
```sql
-- Migration already partially ran, it's safe to continue
```

### Issue: Admin page shows 403
```sql
-- Verify admin role
SELECT * FROM public.user_roles 
WHERE user_id = 'YOUR_UUID' AND role = 'admin';

-- If empty, assign again:
INSERT INTO public.user_roles (user_id, role, assigned_by)
VALUES ('YOUR_UUID', 'admin', 'YOUR_UUID')
ON CONFLICT DO NOTHING;
```

### Issue: App won't start
```bash
# Clear node_modules and reinstall
rm -rf node_modules
npm install
npm run dev
```

### Issue: Leaderboard empty
```sql
-- This is normal - take a quiz first, then check
SELECT COUNT(*) FROM public.quiz_completions;
SELECT * FROM public.leaderboard_all_time LIMIT 5;
```

### Issue: Edge functions not responding
- Go to Supabase Dashboard → Edge Functions → Logs
- Check for error messages
- Verify secrets are set correctly
- Re-deploy: `supabase functions deploy generate-quiz`

---

## 📞 STILL STUCK?

**Check these in order:**

1. **Supabase Dashboard**
   - Project Settings → API (verify keys)
   - SQL Editor → Run test queries
   - Authentication → Users (verify admin user exists)
   - Edge Functions → Logs (check for errors)

2. **Local App**
   - Open browser console (F12)
   - Check for JavaScript errors
   - Check Network tab for failed API calls

3. **Documentation**
   - Full guide: `COMPLETE_DB_MIGRATION_GUIDE.md`
   - Troubleshooting: https://supabase.com/docs/guides/troubleshooting

---

## 🎉 YOU'RE DONE!

Your database is now ready to use with:
- ✅ 14 tables with proper relationships
- ✅ Row-level security on all tables
- ✅ Admin panel functionality
- ✅ Quiz system with leaderboards
- ✅ AI-powered edge functions
- ✅ Content moderation system
- ✅ User role management

**Next Steps:**
1. Add sample monuments in admin panel
2. Create quiz templates
3. Test quiz completion & leaderboard
4. Customize styling as needed
5. Deploy to production

**Production Deployment:**
```bash
npm run build
# Then deploy using Vercel, Netlify, or your preferred host
```

---

**Questions?** Check COMPLETE_DB_MIGRATION_GUIDE.md or Supabase documentation.
