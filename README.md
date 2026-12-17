# Versuance Learning Hub

A learning platform where the team logs in, takes courses (lessons, notes, video, quizzes), tracks progress and asks an AI tutor. This is the **internal launch** version (anyone can sign up as a learner; admins are set from a short list; no payments). The database is already shaped so public sign-up and Razorpay payments (DS-34) can be added later without a rebuild.

## What is inside

| Feature | How it works |
|---|---|
| Invite-only login | Only emails on the `allowed_emails` list can create an account. Roles: `learner`, `admin`. |
| Courses, modules, lessons | Lessons are written in Markdown, grouped into modules, with an optional YouTube/Vimeo video (embedded, with a link fallback). |
| Quizzes | Stepper quiz, graded **on the server** (correct answers are not sent to the browser first), explanations shown after submitting, best score saved. |
| Progress | Mark lesson complete, course progress ring, dashboard with "Continue learning", quiz accuracy. |
| AI tutor | Server route that calls **Groq (free tier)** or **Claude (paid)**, chosen with one setting (`TUTOR_PROVIDER`). Two modes: ask questions, or "Quiz me" (the tutor asks 4 questions one by one). Sends only the lesson sections relevant to the question. Daily limit per person, atomic in the database. Refunds the question if the AI errors. |
| Admin screen | Create/edit/publish courses, add/edit/reorder lessons, edit quiz questions, manage the team list and roles, see each person's progress. |
| Security | Row-level security in the database (learners see only their own progress; only admins can write content) **plus** admin checks in every server action. |
| Courses included | **SAP S/4HANA Basics**, **SAP ABAP** and **SAP FS-CD Collections and Disbursements** (8 lessons and 32 quiz questions each), plus **Digital Marketing Foundations** (6 lessons) and **Web & AI Foundations for Tech Teams** (5 lessons). |

**Stack:** Next.js 15 (App Router, JavaScript) · Supabase (Auth + Postgres) · AI tutor via Groq free tier or Claude API (server-side) · plain CSS (pastel design system in `app/globals.css`) · hosted on Vercel · DNS on Cloudflare.

```
app/
  (auth)/        login, signup, forgot password
  (app)/         dashboard, courses, lessons, account, admin
  api/tutor/     the AI tutor route (server only)
  auth/callback/ email-link handler
components/      Quiz, TutorChat, Header, CourseCard, ...
lib/             supabase clients, auth helpers, server actions (learn, admin), utils
supabase/        schema.sql, open_signup.sql + one seed file per course
middleware.js    keeps sessions fresh and sends logged-out visitors to /login
```

---

## Setup (about 45 minutes)

### 1. Put the code in your repo and install

Copy everything from this folder into your cloned `versuance-learning-hub` repo (keep its hidden `.git` folder), then:

```bash
npm install
```

You need Node.js 18.18 or newer.

### 2. Create the Supabase project

1. Sign in at supabase.com and create a project. Choose a region near your users (for India, **Mumbai / ap-south-1**). Save the database password somewhere safe (a password manager, not chat or Jira).
2. Open **SQL Editor → New query**, paste the contents of `supabase/schema.sql`, click **Run**.
3. Run the course files the same way, one at a time: `seed_sap_s4hana_basics.sql`, `seed_sap_abap.sql`, `seed_sap_fscd.sql`, and optionally `seed_digital_marketing.sql` and `seed_tech_foundations.sql`. Each is safe to run again (existing courses are not duplicated or overwritten).
4. **Allow your admin first.** In the SQL Editor run (use Snehith's real email, lowercase):

   ```sql
   insert into public.allowed_emails (email, role) values ('snehith@versuance.com', 'admin');
   ```

   Then Snehith creates his account on the site (step 5). **Add the other people afterwards from the Admin screen** (Admin → Team). Doing it in this order means nobody can grab the admin account by guessing the email.

### 3. Supabase Auth settings

In **Authentication**:

- **URL Configuration → Site URL:** `https://learning.versuance.com` (use `http://localhost:3000` while testing).
- **Redirect URLs:** add `http://localhost:3000/**`, `https://learning.versuance.com/**` and, for preview deployments, `https://*.vercel.app/**`.
  *This is the fix for "login works on my laptop but not live".*
- **Email confirmation and sending.** The built-in Supabase email sender is heavily rate-limited and, on the free plan, may only deliver to members of your Supabase organisation. For a smooth launch choose one:
  - **Recommended:** set up **custom SMTP** (Authentication → SMTP Settings, for example Google Workspace SMTP or a service like Resend) and keep **Confirm email ON**. This also makes "Forgot password" work reliably.
  - **Quick start for a 4-person internal test only:** turn **Confirm email OFF**. Because anyone can now sign up, **switch Confirm email back on (with your own SMTP) before sharing the link widely**. Otherwise someone could sign up with an email address that is not theirs.

### 4. Set up the AI tutor (optional: the rest of the site works without it)

Pick **one** service with `TUTOR_PROVIDER` in `.env.local`:

**Option A: Groq (free tier, the default for the internal launch)**
1. Sign up at console.groq.com (no credit card needed for the free tier) and open **API Keys → Create API Key**.
2. Put it in `.env.local`: `GROQ_API_KEY=gsk_...` and keep `TUTOR_PROVIDER=groq`.
3. Check **Settings → Limits** in the Groq console. The free tier is small and **shared by everyone on the account**: at the time of writing, 30 requests/minute, 1,000 requests/day, 8,000 tokens/minute and 200,000 tokens/day for the `openai/gpt-oss` models. That is roughly 80 tutor questions a day in total, so keep `TUTOR_DAILY_LIMIT` low (10 is the default). Groq may change these limits, so re-check the Limits page. If the limit is hit, learners see a friendly "busy, try again in a minute" message and are not charged a question.

**Option B: Claude (paid, recommended once paying trainees arrive)**
1. Create a key in the Anthropic Console (console.anthropic.com), add a little credit and **set a monthly spend limit**.
2. In `.env.local`: `TUTOR_PROVIDER=anthropic` and `ANTHROPIC_API_KEY=sk-ant-...`. The default model is the small, inexpensive `claude-haiku-5-5` (change with `ANTHROPIC_MODEL`). A Claude chat subscription does not include API use.

Switching later only means changing these values (locally and in Vercel). No code changes. Keep keys private and check current prices before launch.

### 5. Run it on your laptop

```bash
cp .env.example .env.local     # then fill in the values (Windows: copy .env.example .env.local)
npm run dev
```

Open http://localhost:3000. Click **Create your account** with the admin email from step 2.4. Then use **Admin → Team** to add the others.

`.env.local` needs: `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` (Supabase → Connect, or Project Settings → API), plus for the tutor `TUTOR_PROVIDER` and `GROQ_API_KEY` (or `ANTHROPIC_API_KEY`), and optionally `GROQ_MODEL`, `ANTHROPIC_MODEL` and `TUTOR_DAILY_LIMIT` (default 10).

> The **anon key** is meant to be public (row-level security protects the data). Do **not** use or paste the Supabase **service_role** key anywhere in this project, it is never needed.

### 6. Push to GitHub

```bash
git add .
git commit -m "Learning Hub internal launch"
git push
```

`.env.local` is already in `.gitignore`. Check `git status` shows no `.env` files before pushing.

### 7. Deploy on Vercel (staging first)

1. In Vercel: **Add New → Project → Import** the GitHub repo. Framework is detected as Next.js.
2. Before the first deploy, add the **Environment Variables** from your `.env.local` (the two Supabase ones, `TUTOR_PROVIDER`, the tutor key `GROQ_API_KEY` or `ANTHROPIC_API_KEY`, and `TUTOR_DAILY_LIMIT`). Use the real values. Never put them in code.
3. Deploy. You get a free test address like `versuance-learning-hub.vercel.app`. Repeat the test journey there (checklist below) before touching the real domain.

> Vercel's free **Hobby** plan is intended for personal, non-commercial use. Because this is for a business, Snehith should decide whether to start on **Pro** (about $20 per month at the time of writing). Check Vercel's current terms and pricing.

### 8. Connect `learning.versuance.com`

1. Vercel → Project → **Settings → Domains → Add** `learning.versuance.com`. Vercel shows the record to create (normally a CNAME).
2. In **Cloudflare → DNS → Add record**: Type **CNAME**, Name **learning**, Target = the value Vercel shows, Proxy status **DNS only (grey cloud)**.
3. **Add this one record only. Do not edit the existing records** (the root CNAME and the MX/TXT records run the main website and the company email). Tell Snehith before adding it.
4. Wait (minutes to a few hours), then check Vercel's Domains page shows "Valid". HTTPS is issued automatically.
5. Make sure `https://learning.versuance.com/**` is in the Supabase redirect URLs (step 3).
6. Check `https://versuance.com` still works exactly as before.

### 9. Backups and the setup note

- Supabase's free plan has **no automatic backups**. Paid plans include daily backups (check current pricing), or schedule your own export. A backup is only real once you have tried restoring it.
- Fill in the one-page setup note (`docs/SETUP_NOTE.md`) and share it with Snehith.

---

## Day-to-day

| I want to... | Do this |
|---|---|
| Add a team member | Admin → Team → "Add a team member's email". Tell them to open **Create your account** on the login page using that email. |
| Make someone an admin | Admin → Team → **Make admin**. |
| Add a course | Admin → Courses → **Create course**, fill the details, add lessons, tick **Published**. |
| Add a lesson with notes, video and quiz | Course page → **Add lesson** → write notes (Markdown), paste a YouTube/Vimeo link, add quiz questions (one option per line). |
| Reorder lessons | Course page in Admin → ↑ / ↓ buttons. |
| Change the tutor's daily limit | Change `TUTOR_DAILY_LIMIT` in Vercel env vars and redeploy. |
| Change the colours | Edit the variables at the top of `app/globals.css`. |
| Roll back a bad release | Vercel → Deployments → pick the previous good one → **Promote to Production**. |

Videos: the seeded lessons have **no video link** yet (links must be checked by a person). Paste real links in Admin → Lesson. If a site blocks embedding, the lesson shows an "open in a new tab" link automatically.

## Test checklist (from the brief)

- [ ] Log in on a phone **and** a laptop (Neha, Snehith, Rajeshwari, and you).
- [ ] Journey: open a course → read a lesson → watch the video → quiz → ask the AI a question → see progress saved after refresh.
- [ ] Failures: wrong password · a new email can sign up and lands as a Learner, not an Admin · AI offline (remove the key temporarily: you should see a friendly message).
- [ ] A normal user opening `/admin` is sent back to the home page and cannot see anyone else's progress.
- [ ] As admin: add a new lesson and quiz question, publish, and see it as a learner.
- [ ] Collect everyone's "what was confusing / what content is wrong or missing" in one list for Snehith.

## Troubleshooting

| Problem | Likely fix |
|---|---|
| Subdomain shows an error or the old site | DNS not updated yet or a typo in the record. Wait, then re-check the name and target. Use a DNS checker site. |
| "Not secure" warning | HTTPS not ready. Check Vercel → Settings → Domains status; confirm the Cloudflare record is **DNS only**. |
| Login works locally but not live | Add the live address to Supabase → Authentication → **Redirect URLs** and set the Site URL. |
| "This email is not on the team list" | Add the email in Admin → Team, then sign up again with that exact email. |
| Confirmation / reset email never arrives | Set up custom SMTP in Supabase (see step 3). |
| Progress not saved | The SQL was not run completely. Re-run `schema.sql` (safe to repeat) and check Supabase → Authentication → Policies. |
| Tutor says it is not switched on | The key for the chosen provider (`GROQ_API_KEY`, or `ANTHROPIC_API_KEY` when `TUTOR_PROVIDER=anthropic`) is missing. Add it (restart `npm run dev` locally, or redeploy on Vercel). |
| Tutor says "busy or reached its free limit" | The Groq free tier is shared and small. Wait a minute, lower `TUTOR_DAILY_LIMIT`, check Groq's Limits page, or switch to Claude (Option B in step 4). |
| Tutor errors or is slow | Check the terminal (locally) or Vercel → Logs for the line starting `tutor error` (it shows the provider and HTTP status). Questions are refunded automatically when the AI fails. A status of 401 means a wrong key. |
| Video will not play inside the page | Some videos block embedding. The page shows an "open in a new tab" link. |
| Something that worked breaks | Promote the previous deployment in Vercel, or `git revert` the commit. |

## Estimated monthly cost (check current prices)

| Item | Internal launch | Later (paying trainees) |
|---|---|---|
| Domain | already owned | same |
| Vercel | Hobby free (personal use) or Pro ≈ $20 | Pro ≈ $20 |
| Supabase | Free | Pro ≈ $25 (includes daily backups) |
| AI tutor | $0 on the Groq free tier (small shared limits) | Claude Haiku API: roughly $22 a year for ~20 trainees at 5 questions a day (about $0.0006 per question, estimate) |

## Next: DS-34 (public paid version)

Already prepared: `courses.price_inr`, the `enrolments` table, per-course FAQs, a `learner` role. Still to build: public sign-up (remove the allowed-list gate or open it by course), Razorpay order + **webhook that enrols the user only after the signature is verified on the server**, the "AI asks questions at the end of each concept" flow per module, privacy and refund pages.

---

*Built without network access in the authoring environment: the database schema, seeds, row-level-security rules and tutor limits were tested on a real Postgres 16, and all JavaScript was syntax-checked, but `npm install` / `next build` could not be run there. If `npm run build` shows an error on your machine, send the full message.*
