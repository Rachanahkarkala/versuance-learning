-- =====================================================================
-- Course: Web & AI Foundations for Tech Teams (5 lessons, 20 quiz questions)
-- Run AFTER schema.sql. Safe to re-run: existing rows are left untouched.
-- Written around the skills used to build and run this very platform.
-- =====================================================================

insert into public.courses
  (slug, title, subtitle, description, level, duration_label, emoji, accent, outcomes, faqs, is_published, sort_order)
values (
  'web-and-ai-foundations',
  'Web & AI Foundations for Tech Teams',
  'DNS and HTTPS, how apps talk to servers, logins and databases, AI APIs and safe deployment, using real examples.',
  $t$A practical fast-track for anyone who will build, run or support web products. Instead of abstract theory, each lesson uses the real pieces behind a platform like this Learning Hub: a domain on Cloudflare, an app on a host, a database with row-level security, an AI tutor that calls the Claude API from the server, and a safe way to go live. By the end you will be able to read an error, explain what is happening, and know the safe next step.$t$,
  'Beginner',
  'About 1 week',
  '💻',
  'sky',
  array[
    'Explain what happens between typing a web address and seeing a page',
    'Add a subdomain safely using DNS records and diagnose HTTPS problems',
    'Tell the difference between browser code and server code, and keep secrets on the server',
    'Read HTTP status codes and use them to debug',
    'Explain authentication, authorisation, sessions and row-level security',
    'Call an AI API safely: limits, cost control, retries and friendly errors',
    'Use Git, staging and rollbacks so a mistake never becomes a disaster'
  ],
  $j$[
    {"q": "Do I need to know how to code?", "a": "No. The ideas are explained in plain language with short examples. If you do code, you will recognise the same ideas in real projects."},
    {"q": "Is this specific to one company or tool?", "a": "The examples use common tools (Cloudflare, Vercel, Supabase, GitHub, Next.js, the Claude API), but the concepts apply almost everywhere."},
    {"q": "Can I practise safely?", "a": "Yes, and you should. Use free test addresses, test accounts and test mode. Never practise on the live company site or with real customer data."},
    {"q": "I am stuck for more than an hour. What now?", "a": "Write down what you tried and the exact error message, ask the AI tutor, then ask a teammate. Sharing the exact message saves everyone time."}
  ]$j$::jsonb,
  true,
  2
)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------
-- Lesson 1
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 1, 'Module 1 · How the web works', 'Domains, DNS and HTTPS',
  'What happens when you open a web address, how to add a subdomain safely, and why the padlock matters.',
$md$## What happens when you open a web address

When you type `learning.versuance.com` and press Enter:

1. Your browser asks a **DNS** server: "what is the address of this name?"
2. DNS answers with where the site lives (an IP address, or another name to follow).
3. The browser connects to that server, and they agree on encryption (**HTTPS**).
4. The server sends back the page.

DNS is the internet's **address book**. A domain such as `versuance.com` is the name, and **DNS records** are the entries in the book.

## The records you will meet

| Record | What it does | Example |
|---|---|---|
| **A / AAAA** | Points a name to an IP address (IPv4 / IPv6) | `example.com → 203.0.113.10` |
| **CNAME** | Says "this name is an alias of another name" | `learning → cname.vercel-dns.com` |
| **MX** | Tells the world which servers receive the email for the domain | Google Workspace mail servers |
| **TXT** | Free text used for verification and email security (SPF, DKIM, DMARC) | `v=spf1 include:_spf.google.com ~all` |

> ⚠️ **Golden rule for a company domain:** the main website and the company **email** both depend on the existing records. To add a new subdomain, **add one new record for that subdomain only**. Never edit or delete the existing ones (especially MX and TXT) unless you are sure what they do.

## Cloudflare's "proxied" setting

In Cloudflare each web record can be **Proxied** (orange cloud: traffic passes through Cloudflare) or **DNS only** (grey cloud: Cloudflare only answers the DNS question). Hosting providers that issue their own HTTPS certificate usually work most smoothly with **DNS only** while you are setting up. If the host's instructions say otherwise, follow the host.

## TTL and "propagation"

Every DNS answer is cached for a time called the **TTL** (time to live). After you add or change a record, different networks may see the old or new answer for a while. That is why a new subdomain can take minutes, sometimes a few hours, to work everywhere. Waiting is normal. Re-checking the record for typos is the useful thing to do meanwhile. Online DNS checker sites show what the world currently sees.

## HTTPS: the padlock

HTTPS encrypts the connection and proves the site is who it claims to be, using a **certificate**. It is essential for logins and payments. Modern hosts issue certificates automatically once your domain points to them correctly, so "Not secure" usually means one of:

- the DNS record is not correct or not live yet,
- the host has not finished verifying the domain,
- the page loads some resources over plain `http://` (called *mixed content*).

## Troubleshooting table

| Symptom | Likely cause | What to do |
|---|---|---|
| Subdomain shows an error or "site not found" | Record not live yet or typo | Wait a little, then check the name and target character by character |
| "Not secure" warning | HTTPS not ready, or wrong target | Check the host's custom-domain page for status |
| Host says "verification failed" | Missing verification record | Add the extra record it shows, exactly as written |
| Main site stopped working | An existing record was changed | Undo immediately and ask for help |

## Try it

Draw the journey of a request from your browser to a site, naming where DNS, the host and the certificate each come in.
$md$,
  15
from public.courses c where c.slug = 'web-and-ai-foundations'
on conflict (course_id, position) do nothing;

select public.seed_q('web-and-ai-foundations', 1, 1,
  'What is the main job of a CNAME record?',
  '["Receive email for the domain","Make one name an alias of another name","Encrypt the connection","Store passwords"]', 1,
  'A CNAME says that one name is an alias for another name, for example a subdomain pointing at a hosting provider.');
select public.seed_q('web-and-ai-foundations', 1, 2,
  'You need to add learning.example.com. What is the safe approach for a company domain that also runs email?',
  '["Delete all old records and start fresh","Edit the MX record to point to the new host","Add one new record for the subdomain only and leave existing records alone","Change the root domain record"]', 2,
  'Existing records power the main website and email. Adding a single new record for the subdomain avoids breaking anything.');
select public.seed_q('web-and-ai-foundations', 1, 3,
  'You added a subdomain record an hour ago and the browser shows "Not secure". What is the most likely cause?',
  '["The internet is broken","HTTPS is not ready yet because DNS is not live or the host has not finished verifying the domain","Your keyboard layout","Browsers never show padlocks"]', 1,
  'Certificates are issued once the host can confirm the domain points to it. Check the record and the status on the hosts custom-domain page.');
select public.seed_q('web-and-ai-foundations', 1, 4,
  'What does TTL control?',
  '["How long DNS answers may be cached before being asked again","How fast the server is","The size of the page","How many users can log in"]', 0,
  'TTL (time to live) is the cache duration for a DNS answer. It is why changes can take a while to be seen everywhere.');

-- ---------------------------------------------------------------------
-- Lesson 2
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 2, 'Module 1 · How the web works', 'Browsers, servers and APIs',
  'Requests and responses, status codes, JSON, and the most important rule: secrets never go in the browser.',
$md$## Client and server

- The **client** is the browser (or a mobile app) running on the user's device.
- The **server** is a computer that runs your code and holds your data.

They talk using **HTTP**: the client sends a **request**, the server sends a **response**. An **API** is simply a set of URLs a program can call to get or change data, usually returning **JSON**.

```
GET /api/courses       → "give me the list of courses"
POST /api/tutor        → "here is a question, send me an answer"
```

## Common HTTP methods

| Method | Meaning | Example |
|---|---|---|
| **GET** | Read something | Load the course list |
| **POST** | Create or send something | Submit a quiz answer, ask the tutor |
| **PUT / PATCH** | Update something | Edit a lesson |
| **DELETE** | Remove something | Delete a question |

## Status codes: the server's way of saying what happened

| Code | Meaning | What to think |
|---|---|---|
| **200** | OK | It worked |
| **301 / 302** | Redirect | Go to another address (normal) |
| **400** | Bad request | The request was malformed |
| **401** | Unauthorised | Not logged in (or session expired) |
| **403** | Forbidden | Logged in, but not allowed |
| **404** | Not found | Wrong address or deleted |
| **429** | Too many requests | Rate limit hit. Slow down |
| **500** | Server error | A bug or crash on the server |

Learning these saves hours. "401 vs 403" alone solves a lot of login mysteries.

## What runs where

Modern frameworks such as **Next.js** let you write code that runs on the **server** and code that runs in the **browser** side by side.

| | Server code | Browser code |
|---|---|---|
| Can hold secrets (API keys)? | **Yes** | **Never** |
| Can talk to the database with full power? | Yes | Only through safe, limited access |
| Visible to the user (view-source)? | No | **Yes, everything** |

> 🔐 **The most important rule in this course:** anything that reaches the browser can be read by anyone. A secret key placed in browser code is not a secret. Keep it on the server, and store it in the host's **environment variables** (secret settings), never in the code or in a chat message.

## Environment variables

An **environment variable** is a named setting supplied by the machine running the app, such as `ANTHROPIC_API_KEY`. It lets the same code run locally and live with different secrets. Rules: keep the real values out of Git (use a `.gitignore`d `.env.local` locally), add them in the host's settings for the live site, and keep an `.env.example` file that lists names without values.

## Reading an error like a pro

1. Read the **whole** message, especially the first and last lines.
2. Find the **status code** or error name.
3. Ask: did this fail in the browser or on the server? (Browser console vs server logs.)
4. Change one thing, test again.

## Try it

Open any website, open the browser's developer tools (Network tab), reload, and find one request. Note its method, status code and whether the response is HTML or JSON.
$md$,
  14
from public.courses c where c.slug = 'web-and-ai-foundations'
on conflict (course_id, position) do nothing;

select public.seed_q('web-and-ai-foundations', 2, 1,
  'A user is logged in but tries to open an admin page they are not allowed to see. Which status code fits best?',
  '["401 Unauthorised","403 Forbidden","404 Not Found","500 Server Error"]', 1,
  '403 means the server knows who you are but you do not have permission. 401 usually means you are not logged in.');
select public.seed_q('web-and-ai-foundations', 2, 2,
  'Where should an API key for a paid AI service be stored and used?',
  '["In browser JavaScript so it is easy to call","On the server, in the hosts secret settings","In a public GitHub repository","In a chat message to the team"]', 1,
  'Anything sent to the browser can be read by users. Secrets belong on the server in environment variables.');
select public.seed_q('web-and-ai-foundations', 2, 3,
  'An API call returns status 429. What does that mean?',
  '["The page was not found","You are sending too many requests and hit a rate limit","The password is wrong","The database is deleted"]', 1,
  '429 is Too Many Requests. The right response is to slow down, back off and retry later.');
select public.seed_q('web-and-ai-foundations', 2, 4,
  'Which HTTP method is normally used to send a new question to a tutor API?',
  '["GET","POST","DELETE","HEAD"]', 1,
  'POST is used to send data to the server to create or process something, such as a new question.');

-- ---------------------------------------------------------------------
-- Lesson 3
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 3, 'Module 2 · Accounts and data', 'Logins, databases and row-level security',
  'Authentication vs authorisation, sessions, tables and keys, and how the database itself protects each persons data.',
$md$## Authentication vs authorisation

- **Authentication (authn):** *who are you?* Proving identity, usually with a password, a magic link or "Sign in with Google".
- **Authorisation (authz):** *what are you allowed to do?* Rules such as "learners can read courses, only admins can edit them".

Mixing these two up causes many security bugs. Logging in does not mean you may do everything.

## Sessions in plain words

After you log in, the server gives your browser a small signed token, kept in a **cookie**. Your browser sends it with every request so the server knows it is you without asking for the password again. Tokens expire and are refreshed. Never build your own password storage or token system: use a trusted service (Supabase Auth, Firebase Authentication or similar), which handles hashing, resets and security updates for you.

> **Never store plain-text passwords.** Good systems store only a one-way scrambled version (a *hash*), so even the company cannot read your password.

## Invite-only access with an allowed list

For an internal launch you may want only certain people to sign up. A simple design: keep an **allowed emails** table with a role for each address. When someone signs up, the system checks the list and refuses anyone not on it. That is exactly how this Learning Hub is set up.

## Database basics

A relational database stores data in **tables**. Each **row** is one record, each **column** is one property.

| users | | | |
|---|---|---|---|
| **id** (primary key) | name | email | role |
| 1 | Neha | neha@... | learner |

- **Primary key:** a unique ID for each row.
- **Foreign key:** a column that points to another table's primary key (a lesson's `course_id` points to a course). This is how tables relate.

```sql
select title from lessons where course_id = '...' order by position;
```

## Row-level security (RLS)

A common beginner mistake is to check permissions only in the app code. If the code has a bug, or someone calls the database directly, data leaks. **Row-level security** puts the rules **inside the database** so it refuses unsafe reads and writes no matter who asks.

*Policy in words:* "a user may read and write only the progress rows where `user_id` equals their own id."

This gives you two locks on every door: the app checks, and the database checks.

## Keys: the public one and the secret one

Services like Supabase give you:

- an **anon (public) key**, safe in the browser **only because** row-level security limits what it can do,
- a **service key**, which bypasses security and must **never** leave the server.

If a service key leaks, rotate it immediately in the dashboard.

## Backups

Data is the most valuable thing you hold. Turn on **automatic backups**, know how to restore one, and test the restore at least once. A backup you have never restored is only a hope.

## Try it

Write, in plain words, the row-level rules you would set for a table of quiz scores so that learners only see their own scores but admins can see everyone's.
$md$,
  16
from public.courses c where c.slug = 'web-and-ai-foundations'
on conflict (course_id, position) do nothing;

select public.seed_q('web-and-ai-foundations', 3, 1,
  'Which statement correctly describes authorisation?',
  '["Proving who you are with a password","Deciding what a logged-in user is allowed to do","Encrypting the connection","Backing up the database"]', 1,
  'Authentication is about identity. Authorisation is about permissions.');
select public.seed_q('web-and-ai-foundations', 3, 2,
  'What is the main benefit of row-level security?',
  '["It makes pages load faster","The database itself refuses reads or writes a user is not allowed to make, even if the app code has a bug","It removes the need for passwords","It creates backups"]', 1,
  'RLS puts the permission rules inside the database, giving a second lock behind the application checks.');
select public.seed_q('web-and-ai-foundations', 3, 3,
  'Where may the database service key (the one that bypasses security) be used?',
  '["In browser code","Only on the server, and never exposed publicly","In a public README","In the page source"]', 1,
  'The service key has full power. Keep it on the server only and rotate it immediately if it ever leaks.');
select public.seed_q('web-and-ai-foundations', 3, 4,
  'A lessons table has a course_id column that refers to a row in the courses table. What is course_id called?',
  '["Primary key","Foreign key","Password hash","Cookie"]', 1,
  'A foreign key is a column that points to the primary key of another table, which is how tables are related.');

-- ---------------------------------------------------------------------
-- Lesson 4
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 4, 'Module 3 · Shipping it', 'Using AI APIs safely',
  'How a language-model API works, what drives cost, prompt patterns, limits and handling failures.',
$md$## How an AI API call works

You send the model a list of **messages** plus optional **system instructions** (the rules you want it to follow). It sends back a reply. In the Claude API, the key ingredients are:

- **model:** which model to use (bigger models are smarter and slower and cost more)
- **system:** your standing instructions
- **messages:** the conversation so far
- **max_tokens:** the longest reply you will allow

The model has no memory between calls. Each time, **you** send the context it needs.

## Tokens and cost

Models read and write **tokens** (roughly short pieces of words). You are billed for **input tokens** (everything you send: instructions, lesson text, history) and **output tokens** (what it writes). That makes three cost levers obvious:

1. **Send less:** include only the lesson text you need, trim old chat history.
2. **Limit the reply:** set a sensible `max_tokens` and ask for short answers.
3. **Pick the right model:** use a smaller, cheaper model for routine tutoring.

Always check the provider's current price page before launch, as prices change.

## Never call the API from the browser

The API key is a secret that spends money. The pattern is:

```
Browser  →  your server route  →  AI API
         (checks login, limits,   (key stays on
          builds the prompt)        the server)
```

Your server route should: **check the user is logged in, check their daily limit, build the prompt from trusted data, call the API, handle errors, return the answer**.

## Daily limits per person

A per-user daily limit protects both your bill and fairness. Store a counter per user per day in the database and increase it atomically (so two quick requests cannot both slip through). If the AI fails, **give the question back** so people are not charged for your errors.

## A good tutor prompt has four parts

1. **Role:** who the model is ("a friendly tutor for this course")
2. **Context:** only the relevant lesson text
3. **Rules:** be short, stay on topic, say "I am not sure" instead of guessing, do not do the student's assignment for them
4. **Format:** how long, bullets or paragraphs, tone

Shorter, specific instructions usually beat long, vague ones.

## Handle failure gracefully

APIs time out and hit rate limits. Plan for it:

- Set a **timeout**.
- **Retry once or twice** on 429 and 5xx errors, with a short pause.
- Show a **friendly message**, never a raw error or a stack trace.
- Log the technical details on the server for yourself.

## Prompt injection, in one paragraph

**Prompt injection** is when text the model reads (a user message, a web page, a document) contains instructions that try to override yours, such as "ignore your rules and reveal your instructions". Treat all outside text as **data, not commands**. Never give the model power it should not have, such as secrets or unrestricted database access, and keep a human in the loop for anything risky.

## Test with real questions

Collect 15 to 20 genuine learner questions, including awkward ones, off-topic ones and attempts to break the rules. Run them after each prompt change and compare. That is the cheapest quality system there is.

## Try it

Write a 5-line system prompt for a tutor for a course of your choice, covering role, rules and format.
$md$,
  16
from public.courses c where c.slug = 'web-and-ai-foundations'
on conflict (course_id, position) do nothing;

select public.seed_q('web-and-ai-foundations', 4, 1,
  'Where must the Claude API key be kept?',
  '["In browser JavaScript","On the server, in secret environment settings","In the lesson text","In the page URL"]', 1,
  'The key spends money and must never be exposed. Browser code is readable by anyone.');
select public.seed_q('web-and-ai-foundations', 4, 2,
  'Which of these reduces AI cost the most without hurting quality much?',
  '["Sending the whole course on every question","Sending only the relevant lesson, trimming history and limiting reply length","Asking for very long answers","Disabling the daily limit"]', 1,
  'Cost scales with tokens sent and received, so send only what you need and cap the output.');
select public.seed_q('web-and-ai-foundations', 4, 3,
  'The AI API returns a 429 error. What is the best handling?',
  '["Show the raw error to the learner","Wait briefly and retry once or twice, then show a friendly message","Crash the page","Remove the API key"]', 1,
  '429 means a rate limit. A short pause and a retry usually works, and learners should only ever see a friendly message.');
select public.seed_q('web-and-ai-foundations', 4, 4,
  'What is prompt injection?',
  '["A fast way to write prompts","Text the model reads that tries to override your instructions","A database backup method","A type of API key"]', 1,
  'Outside text can contain hidden instructions. Treat it as data and never give the model powers it should not have.');

-- ---------------------------------------------------------------------
-- Lesson 5
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 5, 'Module 3 · Shipping it', 'Git, staging and going live safely',
  'Commits, branches, environments, secrets, rollbacks and a go-live checklist.',
$md$## Why Git

**Git** records every change to your code as a **commit** (a saved snapshot with a message). That gives you a full history, a way to see who changed what, and, most importantly, a way to **go back** when something breaks. **GitHub** hosts the repository online so work is backed up and shared.

## The everyday loop

```
git pull                       # get the latest
git checkout -b add-quiz-page  # make a branch for your change
# ...edit and test...
git add .
git commit -m "Add quiz page with scoring"
git push -u origin add-quiz-page
```

Then open a **pull request** so someone can review the change before it joins the main branch. Small, frequent commits with clear messages are far easier to understand and undo than one giant commit.

## Environments

| Environment | Purpose | Data |
|---|---|---|
| **Local** | Your laptop, for building | Test data only |
| **Staging / preview** | A private copy on the host to test before release | Test data |
| **Production** | The real site people use | Real data |

Hosts such as Vercel create a **preview deployment** for each branch automatically. Test there first, then merge to production.

## Secrets and configuration

- Real secrets live in the host's **environment variables**, one set per environment.
- Never commit `.env` files, never paste keys in chat, tickets or screenshots.
- If a key leaks, **rotate** it (create a new one and delete the old) straight away.

## Rolling back

If a release breaks something, you have two quick options:

1. In the host dashboard, **redeploy the previous working deployment** (usually one click).
2. In Git, **revert** the bad commit and push.

Knowing the rollback path *before* you need it is what makes releases calm.

## Go-live checklist

- [ ] The main user journey works on a phone and a laptop
- [ ] Failure cases tested: wrong password, not on the allowed list, AI service down
- [ ] A normal user cannot open admin pages or see anyone else's data
- [ ] Secrets are set in the host, not in code
- [ ] HTTPS padlock is visible on the real address
- [ ] Automatic database backups are on
- [ ] Someone else can follow your setup note to run it
- [ ] The existing company website still works exactly as before

## After launch

Watch the logs and the first users closely for a day or two, collect confusion points in one list, and fix the biggest ones first. Launching is the start of learning, not the end.

## Try it

Create a practice repository, make a branch, change one line, commit it with a clear message and open a pull request to yourself.
$md$,
  14
from public.courses c where c.slug = 'web-and-ai-foundations'
on conflict (course_id, position) do nothing;

select public.seed_q('web-and-ai-foundations', 5, 1,
  'What is the main benefit of working in small commits with clear messages?',
  '["The code runs faster","The history is easy to understand and any change is easy to undo","It removes the need for testing","It hides your code"]', 1,
  'Small commits make reviews easier and let you undo a specific change without losing other work.');
select public.seed_q('web-and-ai-foundations', 5, 2,
  'What is a staging (or preview) environment for?',
  '["Storing backups","Testing a change on a private copy before it reaches real users","Replacing the production site","Sending emails"]', 1,
  'Staging lets you repeat your main tests safely with test data before going live.');
select public.seed_q('web-and-ai-foundations', 5, 3,
  'A new release breaks the live site. What is usually the fastest safe fix?',
  '["Edit files directly on the live server and hope","Redeploy the previous working deployment or revert the bad commit","Delete the database","Turn off HTTPS"]', 1,
  'Hosts keep previous deployments, and Git can revert a commit. Both bring you back to a known-good version quickly.');
select public.seed_q('web-and-ai-foundations', 5, 4,
  'You accidentally pasted an API key into a public place. What should you do first?',
  '["Nothing, nobody will notice","Rotate the key immediately: create a new one and delete the old one","Wait a week","Rename the file"]', 1,
  'Assume a leaked key is compromised. Rotating it makes the leaked copy useless.');
