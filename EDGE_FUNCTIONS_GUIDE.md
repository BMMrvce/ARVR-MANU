# 🤖 EDGE FUNCTIONS DEPLOYMENT & USAGE GUIDE
## AI-Powered Functions for Your Heritage Platform

---

## 📋 OVERVIEW

Your project includes **3 AI-powered Edge Functions** that run on Supabase:

| Function | Purpose | API Used | Input | Output |
|----------|---------|----------|-------|--------|
| **generate-quiz** | AI generates quiz questions from monument description | Lovable/Gemini | Monument text + difficulty | JSON array of quiz questions |
| **summarize-text** | AI summarizes long text concisely | Lovable/Gemini | Text + length preference | Summarized text |
| **text-to-speech** | Converts text to audio (EN & Kannada) | Google Cloud TTS | Text + language | MP3 audio (base64) |

---

## 🚀 DEPLOYMENT STEPS

### Step 1: Install Supabase CLI

```bash
# macOS / Linux via Homebrew
brew install supabase/tap/supabase

# Or use npm (works on all platforms)
npm install -g supabase

# Verify installation
supabase --version
# Should output: supabase-cli 1.x.x
```

### Step 2: Authenticate & Link Project

```bash
# Navigate to project directory
cd /home/bmm/Documents/manu/Project2

# Login to Supabase (one-time)
supabase login
# Opens browser to authenticate

# Link to your new project
supabase link --project-ref YOUR_PROJECT_REF
# Find YOUR_PROJECT_REF in Supabase URL: https://YOUR_PROJECT_REF.supabase.co
```

### Step 3: Deploy All Functions

```bash
# Deploy generate-quiz
supabase functions deploy generate-quiz

# Deploy summarize-text
supabase functions deploy summarize-text

# Deploy text-to-speech
supabase functions deploy text-to-speech

# Expected output for each:
# ✓ Generated types for function
# ✓ "generate-quiz" created
```

### Step 4: Configure Secrets

**In Supabase Dashboard:**

1. Go to **Edge Functions** in the left menu
2. Click **Secrets** tab
3. Add API keys:

```
Key: LOVABLE_API_KEY
Value: [your_lovable_key]

Key: GOOGLE_TTS_API_KEY
Value: [your_google_tts_key]
```

**How to get keys:**

**LOVABLE_API_KEY:**
- Go to https://dev.lovable.dev
- Account Settings → API Keys
- Create or copy existing key

**GOOGLE_TTS_API_KEY:**
- Go to https://cloud.google.com/
- Create project → Enable Text-to-Speech API
- Create service account → Generate API key

---

## 📚 FUNCTION DETAILS & USAGE

### 1️⃣ GENERATE-QUIZ Function

**Purpose:** AI generates multiple-choice quiz questions from monument description

**Location:** `supabase/functions/generate-quiz/index.ts`

**How to Call:**

```typescript
const response = await fetch(
  `https://YOUR_PROJECT_REF.supabase.co/functions/v1/generate-quiz`,
  {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer YOUR_ANON_KEY`
    },
    body: JSON.stringify({
      monumentText: 'The Taj Mahal is a white marble mausoleum built in the 17th century by Mughal Emperor Shah Jahan. It is located in Agra, India.',
      difficulty: 'medium',  // easy, medium, hard
      questionCount: 5
    })
  }
);

const data = await response.json();
console.log(data.questions);
```

**Input Parameters:**

```typescript
{
  monumentText: string;        // Required: Monument description/history
  difficulty?: string;         // Optional: 'easy' | 'medium' | 'hard' (default: 'medium')
  questionCount?: number;       // Optional: Number of questions (default: 5)
}
```

**Response Format:**

```json
{
  "questions": [
    {
      "question": "In which century was the Taj Mahal built?",
      "options": [
        "15th century",
        "17th century",
        "18th century",
        "20th century"
      ],
      "correctAnswer": 1,
      "explanation": "The Taj Mahal was built in the 17th century (1632-1653) by Mughal Emperor Shah Jahan."
    },
    // ... more questions
  ]
}
```

**API Requirements:**
- ✅ `LOVABLE_API_KEY` environment variable set
- ✅ Valid monument text (min 50 characters recommended)
- ✅ Authenticated request (Bearer token)

**Integration Example (React Component):**

```typescript
const generateQuiz = async () => {
  try {
    const response = await supabase.functions.invoke('generate-quiz', {
      body: {
        monumentText: monument.description,
        difficulty: 'medium',
        questionCount: 5
      }
    });

    // Save questions to database
    for (const question of response.questions) {
      await supabase.from('quiz_questions').insert({
        quiz_template_id: quizId,
        question: question.question,
        options: question.options,
        correct_answer: question.correctAnswer,
        explanation: question.explanation
      });
    }
  } catch (error) {
    console.error('Quiz generation failed:', error);
  }
};
```

**Cost:**
- Uses Lovable API (Gemini)
- ~0.0001 - 0.001 API call cost per quiz
- Set rate limits to prevent abuse

---

### 2️⃣ SUMMARIZE-TEXT Function

**Purpose:** AI summarizes long text into shorter, digestible summaries

**Location:** `supabase/functions/summarize-text/index.ts`

**How to Call:**

```typescript
const response = await fetch(
  `https://YOUR_PROJECT_REF.supabase.co/functions/v1/summarize-text`,
  {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer YOUR_ANON_KEY`
    },
    body: JSON.stringify({
      text: 'Long monument description or story here...',
      length: 'short'  // short, medium, detailed
    })
  }
);

const data = await response.json();
console.log(data.summary);
```

**Input Parameters:**

```typescript
{
  text: string;           // Required: Text to summarize
  length?: string;        // Optional: 'short' | 'medium' | 'detailed' (default: 'short')
}
```

**Response Format:**

```json
{
  "summary": "The monument is significant for...",
  "length": "short",
  "originalLength": 2500
}
```

**Length Options:**
- **short**: 2-3 sentences
- **medium**: 1 paragraph (4-5 sentences)
- **detailed**: 2-3 paragraphs with key historical details

**Integration Example (React Component):**

```typescript
const summarizeStory = async (storyContent: string) => {
  try {
    const response = await supabase.functions.invoke('summarize-text', {
      body: {
        text: storyContent,
        length: 'medium'
      }
    });

    return response.summary;
  } catch (error) {
    console.error('Summarization failed:', error);
  }
};
```

**Use Cases:**
- Summarize long user-submitted stories
- Create preview text for monument cards
- Generate description snippets for search results
- Auto-generate SEO meta descriptions

**Cost:**
- Uses Lovable API (Gemini)
- ~0.0001 - 0.001 per call
- Cache summaries in database to avoid repeated calls

---

### 3️⃣ TEXT-TO-SPEECH Function

**Purpose:** Converts text to natural-sounding audio (English & Kannada)

**Location:** `supabase/functions/text-to-speech/index.ts`

**How to Call:**

```typescript
const response = await fetch(
  `https://YOUR_PROJECT_REF.supabase.co/functions/v1/text-to-speech`,
  {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer YOUR_ANON_KEY`
    },
    body: JSON.stringify({
      text: 'The Taj Mahal is a white marble mausoleum.',
      language: 'en'  // en or kn
    })
  }
);

const data = await response.json();
const audioBase64 = data.audioContent;
```

**Input Parameters:**

```typescript
{
  text: string;              // Required: Text to convert
  language?: string;         // Optional: 'en' | 'kn' (default: 'en')
}
```

**Supported Languages:**
- **en**: English (US) - Neural voice
- **kn**: Kannada (India) - Standard voice

**Response Format:**

```json
{
  "audioContent": "//NExAASDxwAOUAAAANIADAaagIAN...",  // Base64 encoded MP3
  "language": "en",
  "contentType": "audio/mpeg"
}
```

**Integration Example (React Component):**

```typescript
const [isPlaying, setIsPlaying] = useState(false);

const playTextAudio = async (text: string, language: string = 'en') => {
  try {
    setIsPlaying(true);
    
    const response = await supabase.functions.invoke('text-to-speech', {
      body: {
        text,
        language: language
      }
    });

    // Convert base64 to blob
    const audioBlob = base64ToBlob(response.audioContent, 'audio/mpeg');
    const audioUrl = URL.createObjectURL(audioBlob);
    
    // Play audio
    const audio = new Audio(audioUrl);
    await audio.play();
    
    setIsPlaying(false);
  } catch (error) {
    console.error('Text-to-speech failed:', error);
    setIsPlaying(false);
  }
};

// Helper function
function base64ToBlob(base64: string, mimeType: string): Blob {
  const byteCharacters = atob(base64);
  const byteNumbers = new Array(byteCharacters.length);
  for (let i = 0; i < byteCharacters.length; i++) {
    byteNumbers[i] = byteCharacters.charCodeAt(i);
  }
  const byteArray = new Uint8Array(byteNumbers);
  return new Blob([byteArray], { type: mimeType });
}
```

**HTML Audio Player:**

```html
<button id="playBtn" onclick="playStoryAudio('Your story text here', 'en')">
  🔊 Listen to Story
</button>

<audio id="audioPlayer" style="width: 100%; margin-top: 10px;"></audio>

<script>
async function playStoryAudio(text, language = 'en') {
  const response = await fetch('/functions/text-to-speech', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ text, language })
  });
  
  const data = await response.json();
  const audioBlob = new Blob(
    [Uint8Array.from(atob(data.audioContent), c => c.charCodeAt(0))],
    { type: 'audio/mpeg' }
  );
  
  const audioUrl = URL.createObjectURL(audioBlob);
  document.getElementById('audioPlayer').src = audioUrl;
  document.getElementById('audioPlayer').play();
}
</script>
```

**Use Cases:**
- Accessible story playback
- Multilingual monument descriptions
- Accessibility feature for users with vision impairments
- AR experience audio narration

**Cost:**
- Google Cloud Text-to-Speech API
- ~0.004 per request (1000-character chunk)
- Cache audio files in storage bucket to avoid repeated requests

---

## 🔧 LOCAL TESTING

### Test Edge Functions Locally

```bash
# Start local Supabase
supabase start

# Deploy functions locally
supabase functions deploy generate-quiz --no-verify-jwt

# Test with curl
curl --location 'http://localhost:54321/functions/v1/generate-quiz' \
  --header 'Content-Type: application/json' \
  --data '{
    "monumentText": "Taj Mahal is a marble mausoleum...",
    "difficulty": "medium",
    "questionCount": 3
  }'
```

### Watch for Changes

```bash
# Auto-reload functions on changes
supabase functions deploy generate-quiz --watch
```

---

## 🛡️ SECURITY & RATE LIMITING

### Set Up Rate Limiting

**In database:**

```sql
-- Create rate limit tracking table
CREATE TABLE IF NOT EXISTS public.function_calls (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  function_name TEXT NOT NULL,
  called_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Create index
CREATE INDEX idx_function_calls_user_function ON public.function_calls(user_id, function_name);

-- Function to check rate limit
CREATE OR REPLACE FUNCTION public.check_rate_limit(
  p_user_id UUID,
  p_function TEXT,
  p_limit_per_hour INT
)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT COUNT(*) FROM public.function_calls
    WHERE user_id = p_user_id
      AND function_name = p_function
      AND called_at > now() - interval '1 hour'
  ) < p_limit_per_hour;
END;
$$ LANGUAGE plpgsql;
```

### Require Authentication

Update edge function code to check authorization:

```typescript
// Add to beginning of each function
if (!request.headers.has('Authorization')) {
  return new Response(
    JSON.stringify({ error: 'Unauthorized' }),
    { status: 401, headers: corsHeaders }
  );
}
```

---

## 📊 COST ESTIMATION

### Monthly Cost (Estimated)

**Lovable API (Quiz & Summarization):**
- 100 quiz generations/month @ $0.0005 each = $0.05
- 500 summarizations/month @ $0.0001 each = $0.05
- **Total: ~$0.10/month**

**Google Cloud TTS:**
- 1000 audio requests/month @ $0.004 each = $4.00
- **Total: ~$4.00/month**

**Supabase Edge Functions:**
- Included in free tier
- 500K invocations/month free

**Total Estimated**: ~$4-5/month for moderate usage

---

## 🚨 TROUBLESHOOTING

### Error: "LOVABLE_API_KEY is not configured"

```bash
# Verify secrets are set in Supabase dashboard
# Edge Functions → Secrets

# Or set locally:
supabase functions secrets set LOVABLE_API_KEY "your_key"
```

### Error: "401 Unauthorized"

```bash
# Make sure you're sending Bearer token
headers: {
  'Authorization': `Bearer ${YOUR_ANON_KEY}`
}
```

### Error: "Failed to generate response"

- Check Edge Functions logs in Supabase Dashboard
- Verify API key is valid
- Check input parameters (required fields present)
- Check monument text length (should be > 50 chars)

### Function Timeout (>10 seconds)

- Break large text into chunks
- Cache results in database
- Use shorter input text
- Increase timeout if needed (contact Supabase support)

---

## 📝 BEST PRACTICES

### 1. Cache Results

```typescript
// Check cache first
const cachedSummary = await supabase
  .from('text_summaries')
  .select('summary')
  .eq('original_text', text)
  .single();

if (cachedSummary.data) {
  return cachedSummary.data.summary;
}

// Generate if not cached
const response = await supabase.functions.invoke('summarize-text', {
  body: { text, length: 'medium' }
});

// Save to cache
await supabase.from('text_summaries').insert({
  original_text: text,
  summary: response.summary
});
```

### 2. Handle Long Text

```typescript
// For text > 5000 chars, break into segments
const maxLength = 5000;
if (text.length > maxLength) {
  const chunk = text.substring(0, maxLength);
  // Process chunk instead
}
```

### 3. Add Error Handling

```typescript
try {
  const response = await supabase.functions.invoke('generate-quiz', { body });
} catch (error) {
  if (error.message.includes('timeout')) {
    // Shorter input or retry
  }
  // Show user-friendly error
  showError('Could not generate quiz. Please try again.');
}
```

### 4. Monitor Usage

```sql
-- Track edge function usage
SELECT 
  function_name,
  COUNT(*) as call_count,
  DATE(called_at) as date
FROM public.function_calls
GROUP BY function_name, DATE(called_at)
ORDER BY date DESC
LIMIT 30;
```

---

## 🔗 USEFUL LINKS

- **Supabase Edge Functions Docs**: https://supabase.com/docs/guides/functions
- **Google Cloud TTS**: https://cloud.google.com/text-to-speech
- **Lovable API**: https://dev.lovable.dev
- **Function Logging**: Go to Edge Functions in Supabase Dashboard and click "Logs"
- **Deployment Status**: https://app.supabase.com/project/YOUR_REF/functions

---

## ✅ VERIFICATION CHECKLIST

- [ ] Supabase CLI installed
- [ ] Project linked with `supabase link`
- [ ] All 3 functions deployed
- [ ] Secrets added to Edge Functions
- [ ] Can invoke functions from frontend
- [ ] Functions return expected responses
- [ ] No timeout errors
- [ ] Proper error handling in place
- [ ] Rate limiting implemented (optional)
- [ ] Costs within budget

---

**Questions?** Check Supabase documentation or the main migration guide.

**Ready to deploy?** Follow the deployment steps above or return to QUICK_MIGRATION_CHECKLIST.md Phase 5.
