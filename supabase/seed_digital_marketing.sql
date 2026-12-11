-- =====================================================================
-- Course: Digital Marketing Foundations (6 lessons, 24 quiz questions)
-- Run AFTER schema.sql. Safe to re-run: existing rows are left untouched.
-- After running, edit anything you like from the Admin screen.
-- =====================================================================

insert into public.courses
  (slug, title, subtitle, description, level, duration_label, emoji, accent, outcomes, faqs, is_published, sort_order)
values (
  'digital-marketing',
  'Digital Marketing Foundations',
  'From funnel basics to SEO, social, paid ads and analytics, built around real business results.',
  $t$This course gives you the full picture of how modern businesses get found, earn trust and win customers online. You will learn the vocabulary, the numbers that matter, and a practical way of working: understand the customer, pick the right channels, run small tests, measure honestly and improve. Every lesson ends with a short quiz, and the AI tutor can quiz you in your own words.$t$,
  'Beginner',
  'About 1 week',
  '📣',
  'rose',
  array[
    'Explain the marketing funnel and choose the right channel for each stage',
    'Calculate CTR, CPC, CPL, CAC, conversion rate and ROAS from real numbers',
    'Build a simple customer persona and a clear value proposition',
    'Do basic keyword research and fix the on-page SEO of a page',
    'Plan a month of social content around 3 to 5 content pillars',
    'Set up and test a small Google or Meta ad campaign sensibly',
    'Track campaigns with UTM links and read the five numbers that matter each week'
  ],
  $j$[
    {"q": "Do I need any prior marketing experience?", "a": "No. The course starts from the basics and builds up. If you can use social media and a web browser, you can follow along."},
    {"q": "How long does each lesson take?", "a": "Roughly 12 to 18 minutes to read, plus 3 to 5 minutes for the quiz. Doing the small Try it activities will take a little longer, and they are worth it."},
    {"q": "Which tools do I need?", "a": "Only a browser. Free tools such as Google Search Console, Google Analytics and Google Keyword Planner are mentioned, and you can look at them as you go."},
    {"q": "What if the tutor cannot answer my question?", "a": "Check the lesson notes and the course FAQs first, then ask the AI tutor. If you are still stuck, write the question down and ask Snehith or Neha."}
  ]$j$::jsonb,
  true,
  1
)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------
-- Lesson 1
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 1, 'Module 1 · Foundations', 'How digital marketing works',
  'The funnel, the channels, and the handful of numbers every marketer talks in.',
$md$## What is digital marketing?

Digital marketing means using online channels (search engines, social media, email, messaging apps, websites) to get the attention of the right people, earn their trust and turn them into customers. The big advantage over a newspaper ad or a hoarding is that it is **measurable** and **targetable**: you can see what happened and you can aim at specific people.

> 💡 **The one idea to remember:** marketing is not "posting content". It is guiding a stranger, step by step, from *"I have a problem"* to *"I trust you and I will buy"*.

## The funnel: how a stranger becomes a customer

| Stage | What the person is thinking | Your goal | Typical tactics |
|---|---|---|---|
| **Awareness** | "I have a problem" or "I am curious" | Get noticed | SEO articles, YouTube, Instagram Reels, ads |
| **Consideration** | "Which option is best for me?" | Build trust | Case studies, comparison pages, free webinars, WhatsApp chat |
| **Conversion** | "I am ready to buy" | Make it easy to say yes | Landing page, clear offer, demo booking, simple checkout |
| **Retention and advocacy** | "Was it worth it?" | Keep them and earn referrals | Email and WhatsApp updates, onboarding, reviews, referral offers |

A common mistake is to push a "Buy now" message at people who are still in the Awareness stage. A good plan has content for **every** stage.

## The three kinds of media

- **Owned**: things you control, such as your website, email list and social profiles.
- **Earned**: attention you did not pay for, such as reviews, mentions, shares and press.
- **Paid**: attention you buy, such as Google Ads and Meta (Facebook and Instagram) ads.

Healthy businesses use paid media to speed things up, while slowly building owned and earned media that keep working without a monthly bill.

## The numbers you will hear every day

| Metric | Formula | Meaning |
|---|---|---|
| **CTR** (click-through rate) | clicks ÷ impressions × 100 | How many people who saw the ad clicked it |
| **CPC** (cost per click) | spend ÷ clicks | Price of one visit |
| **Conversion rate** | conversions ÷ visitors × 100 | How many visitors took the action you wanted |
| **CPL** (cost per lead) | spend ÷ leads | Price of one enquiry |
| **CAC** (customer acquisition cost) | spend ÷ new customers | Price of one paying customer |
| **ROAS** (return on ad spend) | revenue ÷ ad spend | Rupees earned for each rupee of ads |

### Worked example

A training institute spends **₹20,000** on ads. The ads get **4,00,000 impressions** and **8,000 clicks**. **160 people** fill the enquiry form and **16 enrol** at ₹15,000 each.

- CTR = 8,000 ÷ 4,00,000 = **2%**
- CPC = 20,000 ÷ 8,000 = **₹2.50**
- Click-to-lead conversion rate = 160 ÷ 8,000 = **2%**
- CPL = 20,000 ÷ 160 = **₹125**
- CAC = 20,000 ÷ 16 = **₹1,250**
- Revenue = 16 × 15,000 = ₹2,40,000, so ROAS = 2,40,000 ÷ 20,000 = **12**

Notice that you cannot judge a campaign from one number. A cheap CPL is useless if none of those leads ever buy.

## Try it

Pick a business near you (a tuition centre, a salon, a bakery). Write down one thing it could do for **each** funnel stage, and say whether each is owned, earned or paid media.
$md$,
  15
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 1, 1,
  'A person is comparing three training institutes and reading reviews. Which funnel stage are they in?',
  '["Awareness","Consideration","Conversion","Retention"]', 1,
  'They already know the problem and are weighing options, which is the Consideration stage. Trust-building content such as case studies and reviews works best here.');
select public.seed_q('digital-marketing', 1, 2,
  'How is CTR (click-through rate) calculated?',
  '["Clicks ÷ impressions × 100","Spend ÷ clicks","Leads ÷ visitors × 100","Revenue ÷ ad spend"]', 0,
  'CTR tells you what share of the people who saw your ad actually clicked it. Spend ÷ clicks is CPC, and revenue ÷ ad spend is ROAS.');
select public.seed_q('digital-marketing', 1, 3,
  'A campaign spends ₹10,000 and brings 50 leads. What is the cost per lead (CPL)?',
  '["₹50","₹200","₹500","₹5,000"]', 1,
  'CPL = spend ÷ leads = 10,000 ÷ 50 = ₹200.');
select public.seed_q('digital-marketing', 1, 4,
  'Which of these is an example of EARNED media?',
  '["A Google ad you paid for","Your own website blog","A customer posting a positive review about you","Your email newsletter"]', 2,
  'Earned media is attention you did not pay for or control, such as reviews, shares and press mentions. Your website and email list are owned media; ads are paid media.');

-- ---------------------------------------------------------------------
-- Lesson 2
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 2, 'Module 1 · Foundations', 'Know your customer',
  'Personas, jobs-to-be-done, research and writing a value proposition people care about.',
$md$## Why this comes before any ad or post

Most failed campaigns do not fail because of bad design or a small budget. They fail because they talk to the wrong person, or say something that person does not care about. Everything else in marketing (keywords, creative, offers) depends on knowing your customer well.

## Build a simple persona

A persona is a short, realistic description of a typical customer. It is a thinking tool, not a work of fiction. Keep it to one page:

- **Who:** age range, city, work or study situation
- **Goal:** what are they trying to achieve?
- **Pain:** what is frustrating or scary about it right now?
- **Where they spend time:** Instagram, LinkedIn, YouTube, WhatsApp groups?
- **What makes them hesitate:** price, trust, time, family approval?

> **Example:** *Priya, 27, junior accountant in Pune.* She wants to move into an SAP finance role to earn more. She is worried that courses are expensive and that she will not finish while working full time. She watches YouTube tutorials in the evening and asks seniors on LinkedIn for advice.

From this one paragraph you can already guess good channels (YouTube, LinkedIn), good content (a free "A day in the life of an SAP consultant" video) and a good objection to answer (flexible timings, payment in instalments).

## Jobs to be done

People do not buy courses, they "hire" them to make progress. A job statement has three parts:

**When** [situation], **I want to** [motivation], **so I can** [outcome].

*When I look at my salary slip and see no growth, I want to learn a skill employers pay more for, so I can change my job within a year.*

Notice that this has nothing to do with age or gender. Jobs explain behaviour better than demographics do.

## How to research without a big budget

1. **Talk to five real customers** for 15 minutes each. Ask what they tried before, what almost stopped them, and what words they use.
2. **Read reviews** of competitors. Repeated complaints are your opportunities.
3. **Use search itself.** Google autocomplete and the "People also ask" box show real questions.
4. **Read your own sales chats and enquiry forms.** The exact phrases customers use are free copywriting.
5. **Check YouTube and Quora comments** on popular videos in your topic.

## Segmenting your audience

- **Demographic:** age, location, job
- **Behavioural:** what they have done (visited pricing page, watched 75% of a video)
- **Intent:** what they are actively looking for (searched "SAP course with placement")

Intent is usually the most valuable segment because those people already want what you sell.

## Writing a value proposition

A value proposition says, in one or two sentences, **who it is for, what they get and why you rather than someone else**.

> *Learn SAP finance in 8 weeks through live classes timed for working professionals, with real project practice and an AI tutor available at midnight.*

Weak version: *"We provide the best quality SAP training."* (Every competitor says this. It tells the customer nothing.)

## Try it

Write **three** "When... I want to... so I can..." statements for a business you know. Then rewrite its tagline as a proper value proposition.
$md$,
  14
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 2, 1,
  'What is the BEST first step when you do not understand your customers yet?',
  '["Run a big ad campaign and see who responds","Talk to a handful of real customers and read their reviews","Copy a competitor ad exactly","Guess based on your own taste"]', 1,
  'Direct conversations and real reviews give you the customers own words, pain points and objections. That is the cheapest and most reliable research.');
select public.seed_q('digital-marketing', 2, 2,
  'A jobs-to-be-done statement focuses mainly on...',
  '["The customers age and gender","The progress or outcome the customer wants to achieve","Your products features","Your competitors prices"]', 1,
  'A job statement describes the situation, motivation and desired outcome. It explains why people buy better than demographics do.');
select public.seed_q('digital-marketing', 2, 3,
  'Which of these is the strongest value proposition?',
  '["We provide the best quality training in India","Learn SAP finance in 8 weeks with live evening classes built for working professionals","Welcome to our amazing institute","Affordable courses for everyone"]', 1,
  'It says who it is for, what they get and what makes it different. The others could be written by any competitor.');
select public.seed_q('digital-marketing', 2, 4,
  'Segmenting people who searched "best SAP course with placement" last week is an example of which kind of segment?',
  '["Demographic","Intent-based","Geographic only","Random"]', 1,
  'Intent segments are based on what people are actively looking for right now. They are usually the closest to buying.');

-- ---------------------------------------------------------------------
-- Lesson 3
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 3, 'Module 2 · Getting found', 'SEO essentials',
  'How search engines work and what to fix on a page so the right people can find you.',
$md$## How search engines work, in three steps

1. **Crawling:** programs follow links across the web to discover pages.
2. **Indexing:** the search engine stores and understands what each page is about.
3. **Ranking:** when someone searches, the engine picks the pages that best match the question and shows them in order.

SEO (search engine optimisation) is the work of making your pages easy to crawl, easy to understand and genuinely worth ranking. It is slow, but the traffic is free of per-click costs and keeps coming.

## The three pillars

| Pillar | What it covers | Examples |
|---|---|---|
| **On-page** | The content and structure of each page | Titles, headings, helpful content, internal links, image descriptions |
| **Technical** | Whether the site works well for machines and phones | HTTPS, mobile-friendly design, fast loading, a sitemap, no broken links |
| **Off-page** | Signals from outside your site | Links from respected sites, mentions, reviews |

## Start with search intent

Before choosing keywords, ask **why** the person is searching.

- **Informational:** "what is SAP FICO" (wants to learn)
- **Navigational:** "versuance login" (wants a specific site)
- **Commercial:** "best SAP course online" (comparing options)
- **Transactional:** "buy SAP course online" (ready to act)

Match the page to the intent. A blog post will not rank for a transactional search, and a sales page will not rank for an informational one.

**Long-tail keywords** are longer, more specific phrases such as "SAP finance course for accountants in Pune". Fewer people search them, but competition is lower and intent is clearer, so they are the best place to start.

## A simple keyword research routine

1. Brainstorm 10 phrases your customer would type.
2. Type each into Google and note the autocomplete suggestions and "People also ask" questions.
3. Check volumes in **Google Keyword Planner** (free with a Google Ads account).
4. Pick one main keyword per page. Do not make two pages fight for the same phrase.

## On-page checklist

- **Title tag:** include the main keyword and make it worth clicking (around 50 to 60 characters so it is not cut off).
- **Meta description:** a short summary that earns the click (around 150 to 160 characters).
- **One H1** that says what the page is about, followed by clear H2 and H3 headings.
- **Short, readable URL:** `/sap-finance-course`, not `/page?id=348`.
- **Helpful, original content** that answers the question completely. Google's guidance is to write for people first.
- **Internal links** to related pages.
- **Image alt text** that describes the picture (also helps people using screen readers).

## Local SEO for Indian businesses

If customers search "near me", set up and complete your **Google Business Profile**: correct name, address, phone, opening hours, photos, and ask happy customers for reviews. Keep your business details identical everywhere. Consider keywords in Hindi or other local languages if your audience uses them.

## Measure it

Use **Google Search Console** (free). It shows which searches show your pages, how often they were clicked, and which pages have problems. Give any SEO change at least a few weeks before judging it.

> 📚 **Read next:** Google's own *SEO Starter Guide* in Google Search Central, at developers.google.com/search. Open it and check it is still current.

## Try it

Choose a page on any website. Write its current title and meta description, then rewrite both for a clear main keyword and intent.
$md$,
  16
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 3, 1,
  'What kind of search intent does "buy SAP course online" show?',
  '["Informational","Navigational","Transactional","None of these"]', 2,
  'The person is ready to act, which is transactional intent. Pages for this should be clear sales or enrolment pages.');
select public.seed_q('digital-marketing', 3, 2,
  'Which of these is a TECHNICAL SEO factor?',
  '["Writing a persuasive headline","Getting a review on Google","Having a fast, mobile-friendly site served over HTTPS","Posting daily on Instagram"]', 2,
  'Technical SEO is about how well the site works for people and crawlers: speed, mobile usability, HTTPS, sitemaps and so on.');
select public.seed_q('digital-marketing', 3, 3,
  'Which free Google tool shows the searches that brought people to your site and any indexing problems?',
  '["Google Keyword Planner","Google Search Console","Google Maps","Google Translate"]', 1,
  'Search Console reports impressions, clicks, average position and technical issues for your own site.');
select public.seed_q('digital-marketing', 3, 4,
  'Why do beginners often start with long-tail keywords?',
  '["They have the highest search volume","They are lower competition and show clearer intent","Google only ranks long phrases","They do not need good content"]', 1,
  'Long-tail phrases get fewer searches but are easier to rank for and attract people who know what they want.');

-- ---------------------------------------------------------------------
-- Lesson 4
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 4, 'Module 2 · Getting found', 'Social media and content marketing',
  'Content pillars, platform fit, hooks, a realistic posting rhythm and what to measure.',
$md$## Content marketing in one sentence

Content marketing means **giving useful or interesting material for free** (articles, videos, posts, tools) so that the right people find you, trust you and come to you when they are ready to buy.

## Start with content pillars

Instead of asking "what should I post today?", choose **3 to 5 pillars**, which are recurring themes, and rotate between them.

| Pillar | Purpose | Example for a training institute |
|---|---|---|
| **Educate** | Show expertise | "3 Excel formulas every accountant should know" |
| **Prove** | Build trust | Student results, testimonials, project demos |
| **Inspire** | Connect emotionally | Career-change stories |
| **Behind the scenes** | Humanise the brand | A day with the trainers |
| **Offer** | Ask for the sale | Batch start dates, a free demo class |

A good rule of thumb is **80/20**: around 80% of posts give value, around 20% ask for something.

## Choose platforms by audience, not by trend

| Platform | Works well for |
|---|---|
| **Instagram** | Visual and short-video content, younger audiences, product and lifestyle brands |
| **LinkedIn** | Professionals, B2B, career and skills content |
| **YouTube** | Long-form teaching that also shows up in search for years |
| **Facebook** | Local communities, groups, an older audience |
| **WhatsApp** | Conversations, updates to people who have opted in |

Doing two platforms well beats being on six badly.

## Hooks: win the first three seconds

Most people decide in about three seconds whether to keep watching or reading. Strong openings:

- **A surprising fact:** "Most freshers lose marks in this one SAP question."
- **A clear promise:** "Learn pivot tables in 60 seconds."
- **A question they are already asking:** "Is an SAP course worth it in 2026?"
- **A mistake to avoid:** "Stop doing this in your resume."

## A realistic rhythm

Consistency matters more than volume. A small team can often sustain **3 posts a week** plus a few stories. Plan a month at a time on a simple calendar (date, pillar, format, topic, owner), and **batch** the work: write several captions on one day, record several videos in one session.

## Engage, do not just broadcast

Reply to comments quickly (the first hour matters), answer questions in DMs, and ask your audience questions. Social media is a conversation, not a noticeboard.

## Measure what matters

| Vanity metric | Outcome metric |
|---|---|
| Likes | Saves and shares |
| Followers | Profile visits and link clicks |
| Views | Enquiries and leads that mention the post |

Likes feel good, but only outcomes pay the bills. Track leads from social with tracking links (you will learn how in the analytics lesson).

## Repurpose everything

One 30-minute webinar can become a blog article, five short clips, a carousel, a LinkedIn post and an email. Create once, publish many times.

> ⚠️ Platforms change features and rules often. Before you plan around a feature, check the platform help pages to confirm how it works today.

## Try it

For a business you know, define **4 content pillars** and write three post ideas under each.
$md$,
  15
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 4, 1,
  'What does the 80/20 guideline for social content suggest?',
  '["80% promotional posts and 20% memes","About 80% value-giving content and 20% direct offers","Post 80 times a month and reply to 20 comments","Spend 80% of your budget on ads"]', 1,
  'Mostly useful, interesting or inspiring content, with a smaller share of direct selling posts, keeps audiences engaged.');
select public.seed_q('digital-marketing', 4, 2,
  'Which platform is usually the best fit for reaching working professionals with career and skills content?',
  '["LinkedIn","A gaming livestream site","Only SMS","Printed flyers"]', 0,
  'LinkedIn is built around professional identity and careers, so skills and career content tends to fit there naturally.');
select public.seed_q('digital-marketing', 4, 3,
  'Which of these is the strongest outcome metric for a training business?',
  '["Number of likes","Follower count","Enquiries and leads that came from the posts","Number of hashtags used"]', 2,
  'Leads and enquiries are directly tied to business results. Likes and followers are vanity metrics unless they lead to action.');
select public.seed_q('digital-marketing', 4, 4,
  'What does "repurposing" content mean?',
  '["Deleting old posts","Turning one piece of content into several formats","Copying a competitors content","Posting the same image on one platform repeatedly"]', 1,
  'A single webinar can become an article, clips, a carousel and an email. It saves time and reaches people who prefer different formats.');

-- ---------------------------------------------------------------------
-- Lesson 5
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 5, 'Module 3 · Growing with paid and owned channels', 'Paid ads on Google and Meta',
  'How search and social ads differ, how to structure and test a campaign, and how to stay within the rules.',
$md$## Two very different kinds of ads

| | **Search ads (Google)** | **Social ads (Meta: Facebook and Instagram)** |
|---|---|---|
| Person's mindset | Actively looking for something | Scrolling, not looking |
| Targeting is based on | What they typed (keywords) | Who they are and what they do (interests, behaviour, audiences) |
| Strength | Catches ready-to-buy demand | Creates demand and reaches people who never searched |
| Creative matters | Words, mostly | Images and video, a lot |

Use search ads to **capture** existing demand and social ads to **create** new demand.

## Google Search Ads: the essentials

- You bid in an **auction** each time someone searches. Your ad position depends on your bid **and** the quality of your ad.
- **Quality Score** is built from expected click-through rate, ad relevance and landing page experience. Better quality means lower costs for the same position.
- **Keyword match types** control how closely a search must match: *broad*, *phrase* and *exact*. Start narrower and widen once you see results.
- **Negative keywords** stop your ad showing for useless searches (for example, "free" or "jobs" if you sell a paid course).
- Write ad text that repeats the searcher's words, states the benefit and ends with a clear call to action.

## Meta Ads: the essentials

Meta campaigns have three levels:

1. **Campaign:** the objective (awareness, traffic, leads or sales)
2. **Ad set:** the audience, budget, schedule and placements
3. **Ad:** the creative (image or video, text, button)

Audiences come in three flavours: **core** (interests, location, age), **custom** (your website visitors, customer list, video viewers) and **lookalike** (people similar to your best customers). To optimise for leads or sales, Meta needs tracking in place, which uses the **Meta Pixel** and/or the **Conversions API**. Creative is the biggest lever: test several versions.

## How to test without wasting money

- **Start small** and increase budgets only when you see something working.
- **Change one thing at a time** (headline, image or audience), otherwise you cannot tell what caused the change.
- **Give tests enough time and data.** Judging after a few clicks is guessing.
- **Match the landing page to the ad.** If the ad promises "free demo class", the page must lead with a free demo class.
- Keep a simple log: what you changed, why, and what happened.

## Know your break-even ROAS

If your profit margin on a sale is 40%, you keep ₹0.40 of every ₹1 of revenue. Break-even ROAS = **1 ÷ margin** = 1 ÷ 0.40 = **2.5**. Below that you lose money on each sale, before even paying staff and rent.

## Stay honest and within the rules

Both platforms review ads against policies, and in India advertising should also follow the guidelines of the **Advertising Standards Council of India (ASCI)**. For a training business, be careful with claims like "guaranteed job" or "earn ₹X lakh". If you cannot prove it for every student, do not promise it. Honest ads also convert better over time because trust lasts.

## Try it

A course sells for ₹12,000 with a 30% margin. What is the break-even ROAS, and what is the most you could spend to get one customer without losing money on the sale?
$md$,
  17
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 5, 1,
  'Which of these is NOT one of the three components of Google Quality Score?',
  '["Expected click-through rate","Ad relevance","Landing page experience","Size of your daily budget"]', 3,
  'Quality Score looks at expected CTR, ad relevance and landing page experience. Your budget size is not part of it.');
select public.seed_q('digital-marketing', 5, 2,
  'What is the correct order of the Meta Ads structure, from top to bottom?',
  '["Ad, Ad set, Campaign","Campaign, Ad set, Ad","Ad set, Campaign, Ad","Audience, Budget, Pixel"]', 1,
  'The objective lives at campaign level, the audience and budget at ad set level, and the creative at ad level.');
select public.seed_q('digital-marketing', 5, 3,
  'Your profit margin on a sale is 25%. What is your break-even ROAS?',
  '["2","4","25","0.25"]', 1,
  'Break-even ROAS = 1 ÷ margin = 1 ÷ 0.25 = 4. You need 4 rupees of revenue per rupee of ads just to break even.');
select public.seed_q('digital-marketing', 5, 4,
  'What is the best way to find out which ad headline works better?',
  '["Change headline, image and audience all at once","Change one element at a time and give each test enough data","Pick the one you like most","Stop all ads for a week"]', 1,
  'Changing one variable at a time lets you attribute any difference to that change.');

-- ---------------------------------------------------------------------
-- Lesson 6
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 6, 'Module 3 · Growing with paid and owned channels', 'Analytics, tracking and conversion',
  'UTM links, GA4 basics, a weekly review routine and simple ways to lift conversion rate.',
$md$## If you cannot measure it, you cannot improve it

Everything in this course ends in one question: **did it work?** Analytics answers it, but only if you set up tracking *before* the campaign starts.

## UTM links: label every link you share

A **UTM** is a small tag added to a link so your analytics tool knows exactly where a visitor came from.

`https://example.com/sap-course?utm_source=instagram&utm_medium=social&utm_campaign=diwali-offer`

| Parameter | Answers | Example |
|---|---|---|
| `utm_source` | Which platform? | instagram, google, newsletter |
| `utm_medium` | What type of channel? | social, cpc, email |
| `utm_campaign` | Which campaign? | diwali-offer |
| `utm_content` (optional) | Which version of the ad or post? | reel-a, reel-b |

> ⚠️ **Be consistent.** "Instagram" and "instagram" appear as two different sources in reports. Pick lowercase and a written naming rule, and stick to it.

## Google Analytics 4 (GA4) in plain words

GA4 records **events** (a page view, a scroll, a button click, a form submission). You mark the important ones as **key events** (previously called conversions) so reports can show them. For a training business, good key events are *enquiry form submitted*, *WhatsApp button clicked*, *demo booked* and *payment completed*.

Useful places to start: the **Acquisition** reports (where visitors come from) and the **Engagement** reports (what they do). Check the GA4 help pages for the current menu names, as Google changes them from time to time.

## Pick one primary goal per page

A page that tries to make people read, subscribe, follow, call **and** buy usually gets none of them. Decide the **one** action that matters for each page and measure it.

## The weekly five-number review

Each week, write down the same five numbers and compare to last week:

1. Visitors (from each main channel)
2. Leads or enquiries
3. Conversion rate (leads ÷ visitors)
4. Cost per lead or customer
5. Revenue or enrolments

Then ask three questions: *What changed? Why do we think so? What one thing will we test next?*

## Improving conversion rate (CRO)

Conversion rate optimisation means getting more of the people who already visit to take action. Check these first:

- **Clear headline** that matches the ad or search that brought them
- **One main call-to-action** button, repeated, not five competing buttons
- **Short forms.** Every extra field loses people
- **Social proof:** real testimonials, numbers, logos
- **Speed and mobile:** most Indian traffic is on phones, so test on a phone with a normal connection
- **Answer objections** (price, time, refund) on the page

When you A/B test, change one thing and wait for enough visitors. With very small traffic, results are mostly noise.

## Why do platforms disagree?

Meta, Google and GA4 will often show different numbers for the same campaign. They use different **attribution** rules (who gets credit: the first click, the last click, or a mix), different time windows and different tracking methods. Pick one source of truth for decisions, and use the others as clues.

## Respect people's data

India's **Digital Personal Data Protection Act, 2023** puts duties on businesses that collect personal data. Be open about what you collect, ask for consent, publish a privacy policy and only collect what you need. Have your policy reviewed by someone qualified.

## Try it

Create three UTM links for the same page (one for Instagram, one for an email and one for a WhatsApp broadcast) using a consistent naming pattern.
$md$,
  16
from public.courses c where c.slug = 'digital-marketing'
on conflict (course_id, position) do nothing;

select public.seed_q('digital-marketing', 6, 1,
  'Which UTM parameter tells you the platform a visitor came from, such as instagram or google?',
  '["utm_campaign","utm_source","utm_content","utm_term"]', 1,
  'utm_source identifies where the traffic originates. utm_medium describes the type of channel, and utm_campaign names the campaign.');
select public.seed_q('digital-marketing', 6, 2,
  'Why should you use consistent, lowercase UTM names?',
  '["Search engines require it","So reports group traffic correctly instead of splitting Instagram and instagram","It makes links shorter","It is a legal requirement"]', 1,
  'Analytics tools treat different spellings as different values, which fragments your reports.');
select public.seed_q('digital-marketing', 6, 3,
  'A landing page has 8 form fields and 3 competing buttons. What is the best first improvement to test?',
  '["Add more animations","Shorten the form and focus on one main call to action","Add more buttons","Remove the headline"]', 1,
  'Fewer fields and one clear action reduce friction. Always change one thing at a time so you can learn from the test.');
select public.seed_q('digital-marketing', 6, 4,
  'Why might Meta Ads Manager and GA4 report different numbers for the same campaign?',
  '["One of them is always wrong","They use different attribution rules, time windows and tracking methods","Because of the weather","GA4 does not track anything"]', 1,
  'Different tools credit conversions differently. Pick one main source of truth and treat the others as supporting evidence.');
