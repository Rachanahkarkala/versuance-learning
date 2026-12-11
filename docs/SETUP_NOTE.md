# Learning Hub: setup note

*Fill this in, then share it with Snehith. Never write passwords or keys in this file.*

**Address:** https://learning.versuance.com
**Last updated:** ____________  **Updated by:** ____________

## Where things run

| Part | Where | Who has access |
|---|---|---|
| Domain and DNS (versuance.com) | Cloudflare | Snehith, ________ |
| App hosting | Vercel (project: ________) | ________ |
| Database and login | Supabase (project: ________, region: ________) | ________ |
| Code | GitHub: versuance-learning-hub (private) | ________ |
| AI tutor | Provider: Groq (free tier) / Claude API (circle one). If Claude: spend limit set to $____ / month in the Anthropic Console | ________ |

Where the secrets live: **Vercel → Settings → Environment Variables** and Supabase / Anthropic dashboards. Never in the code, Jira or chat.

## Monthly cost

| Item | Plan | Cost |
|---|---|---|
| Vercel | | |
| Supabase | | |
| Claude API (estimate) | | |
| **Total** | | |

## How to add a user

Admin → Team → enter their email → **Add to team**. Ask them to open the login page and choose **Create your account** with that exact email.

## How to add a course

Admin → **Create course** → fill details → **Add lesson** (notes in Markdown, optional video link, quiz questions) → tick **Published** → **Save course**.

## Backups

Backup method: ____________  Last restore test: ____________

## If something breaks

1. Vercel → Deployments → promote the previous working deployment.
2. Check Vercel → Logs.
3. Message Snehith with what you tried.

## Changes to the main website's DNS

None. Only one new record was added: `CNAME learning → ________` (DNS only).
