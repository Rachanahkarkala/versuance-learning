-- =====================================================================
-- Course: SAP S/4HANA Basics (8 lessons, 32 quiz questions)
-- Run AFTER schema.sql. Safe to re-run: existing rows are left untouched.
-- =====================================================================

insert into public.courses
  (slug, title, subtitle, description, level, duration_label, emoji, accent, outcomes, faqs, is_published, sort_order)
values (
  'sap-s4hana-basics',
  'SAP S/4HANA Basics',
  'From ERP concepts to your first Fiori app: editions, navigation, organisational structure, master data, the Universal Journal, end-to-end processes and clean-core thinking.',
  $t$A structured, practical introduction to SAP S/4HANA for people who are new to SAP, or who know one area and need the full picture. Every lesson ties a concept to a real business situation (buying a laptop, invoicing a customer, closing the month), shows what the system actually does behind the scenes, and ends with a hands-on exercise and a quiz. You will leave able to explain what S/4HANA is, find your way around the system, read a finance document, describe the main business processes end to end, and speak the language used in SAP projects.$t$,
  'Beginner',
  'About 2 weeks',
  '🏢',
  'lavender',
  array[
    'Explain what SAP S/4HANA is, how it differs from SAP ECC, and why companies move',
    'Compare the Cloud Public, Cloud Private and on-premise editions and choose one for a scenario',
    'Navigate the SAP Fiori launchpad and know when SAP GUI is still used',
    'Describe the organisational structure (client, company code, plant and more) and the difference between master and transactional data',
    'Explain the Business Partner approach and the Universal Journal (ACDOCA)',
    'Walk through Procure-to-Pay and Order-to-Cash and name the accounting entries behind each step',
    'Understand CDS views, embedded analytics, clean core, extensibility and the main migration paths'
  ],
  $j$[
    {"q": "Do I need an IT or finance background?", "a": "No. The course starts from first principles and explains every term. A little curiosity about how businesses run is enough."},
    {"q": "Will I get access to a real SAP system?", "a": "The lessons describe what you will see on screen, and the exercises are designed so you can follow them with a training or sandbox system if your team provides one. Ask your trainer or manager which system to use. Never practise in a live company system."},
    {"q": "Which release is this based on?", "a": "The concepts apply to all current releases. Where menus or app names differ between cloud and on-premise, the lessons say so. Always check the exact behaviour in your own system and release."},
    {"q": "What should I learn next?", "a": "Pick the direction that fits your role: SAP ABAP if you want to build and extend, or FS-CD (Collections and Disbursements) if you are heading into insurance finance. Both courses are in this Learning Hub."}
  ]$j$::jsonb,
  true,
  -30
)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------
-- Lesson 1
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 1, 'Module 1 · Foundations', 'What SAP S/4HANA is and why it exists',
  'ERP in plain words, the history from R/3 to S/4HANA, what the in-memory database changes, and the most common misunderstandings.',
$md$## ERP in plain words

An **ERP** (Enterprise Resource Planning) system is one shared system that runs the core processes of a company: selling, buying, stock, production, accounting, HR. The key word is *shared*. When a salesperson confirms an order, the warehouse sees it, finance can plan for the invoice, and nobody retypes anything.

Imagine a customer orders 100 chairs. In a well-run ERP:

1. Sales records the **sales order**.
2. The warehouse is told to **deliver** 100 chairs, and stock goes down when they leave.
3. Finance creates the **invoice**, and the money owed appears in accounting automatically.
4. When the customer pays, the invoice is **cleared**.

One data trail, no copying between spreadsheets. That is the promise of ERP, and SAP has been delivering it for over 50 years.

## A short history

| Generation | Era | What it was |
|---|---|---|
| **R/1, R/2** | 1970s to 1980s | Mainframe software, early real-time processing |
| **R/3** | 1992 | Client-server: a database, application servers and the SAP GUI |
| **SAP ECC (ERP 6.0)** | mid-2000s | The long-lived successor of R/3, still used by many companies today |
| **SAP S/4HANA** | 2015 onwards | A rebuilt ERP designed for the SAP HANA database |

SAP describes S/4HANA as **Business Suite 4 SAP HANA**. It is often called the fourth generation after R/1, R/2 and R/3.

## What is HANA, and why does it change so much?

**SAP HANA** is a database that keeps its working data **in memory** (RAM) and stores tables **by column** instead of by row.

- Reading one column of a billion rows (for example "all amounts") is very fast and compresses well.
- Because queries are fast, the system no longer needs many **pre-calculated totals and aggregate tables** that older SAP systems kept just to avoid slow reports. In S/4HANA the totals are calculated when you ask.
- Heavy calculations can run **inside the database** instead of copying data to the application server first. Developers call this **code pushdown**.

The result you notice as a user: reports on live data, fewer batch jobs and a simpler data model.

## What actually changed for the business

- **A simplified data model.** Many duplicate tables were merged. In Finance, one table (ACDOCA) now holds what several used to (lesson 5).
- **SAP Fiori** as the main user experience: role-based apps in the browser (lesson 3).
- **Business Partner** replaces separate customer and vendor records (lesson 4).
- **Embedded analytics** so you can analyse live transactions without exporting them first (lesson 7).
- **Clean core** thinking: keep the standard system untouched and extend it in controlled ways (lesson 8).

## Why companies move now

SAP has announced that mainstream maintenance for the older SAP ERP/ECC generation ends at the end of 2027, with paid extended options beyond that. Check SAP's current statement for the exact dates, because they have been adjusted over time. Beyond deadlines, companies move for faster reporting, simpler processes and a platform that receives new capabilities, including embedded AI features.

> ⚠️ **Two common misunderstandings.** (1) *"S/4HANA is just the HANA database."* No. HANA is the database. S/4HANA is the **business application** built for it. (2) *"S/4HANA is just ECC running on HANA."* No. ECC can run on HANA, but S/4HANA has a different, simplified data model and new applications.

## Try it

On paper, draw the order-to-cash story of a business you know (a shop, a cafe, an online seller): order, delivery, invoice, payment. Mark every place where, in real life, someone has to copy the same information into a second system or spreadsheet. Those are the gaps an ERP closes.

## Key takeaways

- ERP = one shared system and one data trail across departments.
- S/4HANA is SAP's current ERP, built for the in-memory HANA database.
- Fast in-memory data lets SAP remove aggregates and simplify the model.
- HANA is the database; S/4HANA is the application. They are not the same thing.$md$,
  25
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 1, 1,
  'Which statement about SAP HANA and SAP S/4HANA is correct?',
  '["HANA is the in-memory database and S/4HANA is the business application built for it", "They are two names for the same product", "HANA is the user interface and S/4HANA is the database", "S/4HANA is only used for HR processes"]', 0,
  'SAP HANA is the database platform. SAP S/4HANA is the ERP application designed to run on it.');
select public.seed_q('sap-s4hana-basics', 1, 2,
  'Why did S/4HANA remove many of the pre-calculated total tables used in older SAP systems?',
  '["Totals are no longer needed in accounting", "SAP stopped supporting reports", "Totals are now stored on paper", "The in-memory column database can calculate totals quickly when they are requested"]', 3,
  'Fast in-memory, column-based processing makes it practical to calculate results on demand, so extra aggregate tables are no longer necessary.');
select public.seed_q('sap-s4hana-basics', 1, 3,
  'What does "code pushdown" mean?',
  '["Pushing code to the production system on Friday", "Deleting old code", "Writing code on the server only", "Moving heavy calculations into the database instead of copying lots of data to the application server"]', 3,
  'Code pushdown lets the database do the heavy data processing close to the data, which reduces data transfer and speeds things up.');
select public.seed_q('sap-s4hana-basics', 1, 4,
  'A colleague says "S/4HANA is just ECC running on a HANA database". What is the best reply?',
  '["Not quite: ECC can run on HANA, but S/4HANA also has a simplified data model, Fiori apps and new applications", "Correct, nothing else changed", "S/4HANA does not use databases", "ECC cannot run on any database"]', 0,
  'Running ECC on HANA only changes the database. S/4HANA is a redesigned application with a simplified data model.');

-- ---------------------------------------------------------------------
-- Lesson 2
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 2, 'Module 1 · Foundations', 'Editions, releases and deployment options',
  'Cloud Public, Cloud Private and on-premise: who runs it, how much you can customise, and how upgrades work.',
$md$## Three ways to get S/4HANA

The same product family is offered in different **deployment models**. The right one depends on how much the company wants to customise and how much of the technical work it wants to hand over.

| | **Cloud Public Edition** | **Cloud Private Edition** | **On-premise** |
|---|---|---|---|
| **Who runs the infrastructure** | SAP (shared, multi-tenant) | SAP or a hosting partner (dedicated, single-tenant) | The customer or its own partner |
| **Customisation** | Limited to approved, upgrade-safe extensions | Wide, with a recommended clean-core approach | Widest, including classic modifications |
| **Upgrades** | Delivered by SAP on a fixed schedule | Planned with the customer, typically once a year | Fully planned and executed by the customer |
| **Typical fit** | Companies that want standard best-practice processes and speed | Large or complex companies that need flexibility but not own hardware | Companies with strict control, regulatory or legacy needs |

You will hear the names **RISE with SAP** and **GROW with SAP**. These are SAP's commercial bundles around the cloud offerings. For a functional consultant the technical question is simply: *which edition is this project on?*, because it decides what you may change.

## How releases are named

SAP names a release by **year and month**. For example, **2508** is the August 2025 release of the cloud product, and the on-premise and private-cloud release is named for the year, such as **2025**. Between full releases SAP ships **feature pack stacks (FPS)** with fixes and smaller features.

Why this matters: when someone says "this works in 2508 but not in 2023", they are talking about the release, and the answer to a question like "does this app exist?" depends on it. Always note the release when you search for help or raise a ticket.

## Standard first: the "fit to standard" idea

Cloud editions work best when a company adapts its process to the **standard** SAP process. This is called **fit to standard**. A short workshop compares your process with SAP's best-practice content, and only real gaps are handled by extension. Companies that copy their old, heavily customised process into a new system lose most of the benefit of moving.

## Where AI fits in

Recent releases include embedded AI features: natural-language search and filters in Fiori apps, summaries, and the Joule assistant. They are delivered in the cloud editions first and some features may require extra licensing or services. As a learner, treat them as helpers on top of normal processes, not a replacement for understanding the process.

> ⚠️ **Do not assume every app or feature exists in every edition.** SAP publishes an **availability** indicator per app in the Fiori Apps Reference Library. Check it before promising something to a client or colleague.

## Try it

Choose the best edition for each case and write a one-line reason:

1. A fast-growing startup with a standard sales and finance process and no IT staff.
2. A manufacturer with heavy custom production logic built over 20 years, wanting SAP to host it.
3. A company that must keep all systems in its own data centre by regulation.

(Suggested answers: 1 Public Edition, 2 Private Edition, 3 On-premise.)

## Key takeaways

- Three models: Cloud Public (most standard), Cloud Private (flexible, hosted) and on-premise (full control).
- Releases are named by year/month (cloud) or year (private/on-premise). Always state the release.
- The more you stay on standard, the easier upgrades are.
- Check app availability per edition before relying on a feature.$md$,
  22
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 2, 1,
  'Which deployment option is multi-tenant, has the most standardised processes, and receives upgrades from SAP on a fixed schedule?',
  '["On-premise", "Cloud Private Edition", "Cloud Public Edition", "A spreadsheet"]', 2,
  'Public Edition is the multi-tenant SaaS option where SAP delivers releases and customers stay close to standard.');
select public.seed_q('sap-s4hana-basics', 2, 2,
  'A release named 2508 means:',
  '["The August 2025 cloud release", "The 2508th bug fix", "A system with 2508 users", "Release number 25 of module 08"]', 0,
  'Cloud releases are named by year and month, so 2508 is August 2025.');
select public.seed_q('sap-s4hana-basics', 2, 3,
  'What is "fit to standard"?',
  '["Copying every old custom report into the new system", "Adapting your process to SAP best-practice processes and extending only where there is a real gap", "Choosing the cheapest hardware", "Removing all users"]', 1,
  'Fit to standard keeps the system close to SAP standard, which makes upgrades and support easier.');
select public.seed_q('sap-s4hana-basics', 2, 4,
  'A company with strict regulation must run SAP only inside its own data centre. Which option fits?',
  '["On-premise", "Cloud Public Edition", "None, this is impossible", "Only a mobile app"]', 0,
  'On-premise installations are run by the customer in its own or its chosen infrastructure.');

-- ---------------------------------------------------------------------
-- Lesson 3
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 3, 'Module 2 · Working in the system', 'Navigating SAP: Fiori launchpad and SAP GUI',
  'Tiles, apps, roles and spaces, how to find any app quickly, and when you still need a transaction code.',
$md$## The SAP Fiori launchpad

Most business users start at the **SAP Fiori launchpad**, a browser home page made of **tiles**. Each tile opens an **app**. Some tiles also show a live number, such as "12 purchase orders waiting for approval".

Three main types of app:

| App type | What it is for | Example |
|---|---|---|
| **Transactional** | Create or change business documents | Create a purchase order |
| **Analytical** | Live reports and KPIs | Sales volume by region |
| **Fact sheet / list** | Look up an object and see everything linked to it | A supplier overview |

### Spaces and pages

Modern launchpads group apps into **spaces** (for example "Procurement") that contain **pages** (for example "Manage Purchasing"). Older systems used **groups and catalogs**. Either way, **what you see depends on your role**. If a colleague has a tile you do not, the usual cause is a missing **role assignment**, not missing software.

## Finding an app fast

1. Use the **search field** at the top. It finds apps by name, and in many releases also finds business objects such as customers or documents.
2. Open the **SAP Fiori Apps Reference Library** (a public SAP website). Search the business task, and it shows the app, the required roles, the release availability and technical names.
3. Use the **app finder** in the launchpad (where available) to see all apps you are allowed to use.

## SAP GUI and transaction codes

Before Fiori, everything ran in the desktop **SAP GUI**. Every function had a short **transaction code** such as `FB50` or `ME21N`. SAP GUI is still used for many tasks, especially in on-premise and private systems, and in a lot of technical work.

| Task | Transaction code | Fiori equivalent (idea) |
|---|---|---|
| Business partner | `BP` | Manage Business Partner apps |
| Display a G/L account balance | `FAGLB03` | Display G/L Account Balances |
| Material master | `MM03` | Manage Product Master Data |

Useful habits in SAP GUI:

- `/n` plus a code jumps to a transaction in the same window (`/nBP`).
- `/o` plus a code opens it in a new window.
- `/nex` closes the session, so use with care.

> ⚠️ **Obsolete does not mean broken today.** SAP marks many old transactions as obsolete in S/4HANA, and the list grows with every release. Some still work but are not recommended. Check the release's simplification information before building a process around an old transaction.

## Personalising your launchpad

You can pin apps you use daily, change the theme, set language and date formats, and (in many releases) create your own page. Spending ten minutes on this saves hours per month.

## Common mistakes

- Asking IT to "install" a missing app instead of requesting the right **role**.
- Opening the Reference Library for the wrong release, then wondering why the app is missing.
- Using GUI shortcuts from habit in a system where the Fiori app is now the supported way.

## Try it

If you have a training system: log in and (1) pin three apps, (2) find the app for creating a purchase order using only the search field, (3) find the same app's name and required role in the Fiori Apps Reference Library, (4) note the release.

## Key takeaways

- Fiori launchpad = tiles/apps by role. SAP GUI + transaction codes still exist.
- A missing tile is usually a role issue.
- The Fiori Apps Reference Library tells you app names, roles and availability per release.
- Check the release before relying on a transaction or app.$md$,
  22
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 3, 1,
  'A colleague can see a Fiori tile for approving purchase requisitions, but you cannot. What is the most likely reason?',
  '["Your browser is too old", "The app is broken for you only", "You are missing the role or authorisation that contains that app", "Tiles are random"]', 2,
  'Fiori content is delivered by roles. A missing tile usually means a missing role assignment.');
select public.seed_q('sap-s4hana-basics', 3, 2,
  'Where do you check an app availability per release and the roles it needs?',
  '["A social media page", "The company canteen", "The Windows start menu", "The SAP Fiori Apps Reference Library"]', 3,
  'The Reference Library lists app details, required roles and availability by release.');
select public.seed_q('sap-s4hana-basics', 3, 3,
  'In SAP GUI, what does entering /nBP in the command field do?',
  '["Jumps to transaction BP in the same window", "Closes SAP", "Opens BP in a new window", "Deletes the Business Partner"]', 0,
  '/n plus a transaction code goes to that transaction in the current session. /o opens a new session.');
select public.seed_q('sap-s4hana-basics', 3, 4,
  'Which app type would you use to see live sales KPIs by region?',
  '["Transactional app", "A printer driver", "Analytical app", "Only SAP GUI"]', 2,
  'Analytical apps show live reports and KPIs based on current data.');

-- ---------------------------------------------------------------------
-- Lesson 4
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 4, 'Module 3 · Organisation and data', 'Organisational structure and master data',
  'Client, company code, plant and the other building blocks, master versus transactional data, and the Business Partner approach.',
$md$## The building blocks of the organisation

SAP mirrors a real company with **organisational units**. Each one answers a question:

| Unit | What it represents | Answers the question |
|---|---|---|
| **Client** | A self-contained system unit with its own data | "Which system environment is this?" |
| **Company code** | A legal entity that produces its own balance sheet | "Which legal company is this?" |
| **Plant** | A place that produces, stores or distributes goods | "Where is the stock or production?" |
| **Storage location** | A stock area inside a plant | "Which shelf or warehouse?" |
| **Purchasing organisation / group** | Who negotiates and who buys | "Who is responsible for buying?" |
| **Sales organisation, distribution channel, division** | Who sells, through which route, which product line | "Who sells what, and how?" |
| **Controlling area** | A unit for internal cost accounting | "Which cost view applies?" |

Example: *Versuance India Pvt Ltd* could be **company code 1000**. Its Pune office is **plant 1100** with storage location **0001**. Sales to dealers use **sales organisation 1000** with distribution channel **10** (direct) and division **00** (common).

> ⚠️ **The most common beginner error:** confusing company code and plant. A company code is a **legal** and accounting unit. A plant is a **logistics** unit. One company code usually owns many plants.

## Master data versus transactional data

| | **Master data** | **Transactional data** |
|---|---|---|
| **What** | Long-lived business objects | Events that happen |
| **Examples** | Customer, supplier, material, G/L account | Purchase order, sales order, invoice, journal entry |
| **Changes** | Rarely | Constantly |
| **Quality rule** | Must be clean: errors repeat in every document | Created from master data |

Bad master data is the single biggest cause of SAP problems. A customer entered twice leads to split balances; a wrong tax setting leads to a wrong invoice every time.

## The Business Partner approach

In older SAP systems a **customer** and a **vendor** were separate records, so a company that was both had two. In S/4HANA the central object is the **Business Partner (BP)**, created with transaction `BP` or Fiori apps.

- One BP can have several **roles**: customer, supplier, contract partner, contact person and more.
- Common roles are `FLCU00` (customer, finance view), `FLCU01` (customer, sales view), `FLVN00` (supplier, finance view) and `FLVN01` (supplier, purchasing view).
- **Customer-Vendor Integration (CVI)** keeps the BP and the traditional customer/supplier records in sync behind the scenes, so existing processes keep working.
- The old creation transactions for customers and vendors are no longer the way to create them. Use the BP.

Benefit: one name, one address, one bank detail, many roles, and no duplicate maintenance.

## The product (material) master

The material master holds data in **views** owned by different departments: basic data, purchasing, sales, plant/storage, accounting. A material exists at **plant level** with its own stock and valuation. In S/4HANA the material number can be up to **40 characters long**, and SAP now often says **product** instead of material.

## Try it

Design the structure for a fictional company *"Green Chairs Ltd"* with factories in Pune and Chennai and a head office in Mumbai. Write down: the company code(s), the plants and one storage location per plant, and the business partner roles you would create for (a) a furniture dealer who buys from you, (b) a wood supplier, (c) a dealer who is also a supplier of packaging.

## Key takeaways

- Company code = legal/accounting unit; plant = logistics unit.
- Master data is long-lived and must be clean; transactional data is created from it.
- Business Partner is the single central record for customers and suppliers, with roles.
- CVI keeps old and new structures in sync.$md$,
  28
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 4, 1,
  'Which organisational unit represents a legal entity that produces its own balance sheet?',
  '["Company code", "Plant", "Storage location", "Division"]', 0,
  'The company code is the legal and accounting unit. A plant is a logistics unit.');
select public.seed_q('sap-s4hana-basics', 4, 2,
  'Which of these is master data?',
  '["A purchase order", "A customer record", "An invoice", "A goods receipt"]', 1,
  'Customers are long-lived business objects (master data). Orders, invoices and receipts are transactional data.');
select public.seed_q('sap-s4hana-basics', 4, 3,
  'What problem does the Business Partner approach solve?',
  '["Slow printers", "Missing company codes", "Separate duplicate records when one party is both a customer and a supplier", "Lost passwords"]', 2,
  'One Business Partner can hold several roles, so you maintain one name, address and bank detail instead of duplicates.');
select public.seed_q('sap-s4hana-basics', 4, 4,
  'What is the purpose of Customer-Vendor Integration (CVI)?',
  '["Printing customer letters", "Hiding data from users", "Deleting old vendors", "Keeping the Business Partner and the classic customer/supplier records in sync"]', 3,
  'CVI synchronises the BP with the traditional customer and supplier structures so existing processes continue to work.');

-- ---------------------------------------------------------------------
-- Lesson 5
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 5, 'Module 4 · Finance and processes', 'Finance in S/4HANA: the Universal Journal',
  'One table for financial and management accounting, ledgers, a worked journal entry and what it means at month end.',
$md$## The old problem

In older SAP systems the same business event was stored **several times**, in different places for different purposes:

- Financial accounting (the legal books) in one set of tables.
- Controlling (internal cost and profit views) in another.
- Assets, material ledger and profitability analysis in others.
- **Totals tables** with pre-added balances so reports were quick.

At month end, finance teams spent days **reconciling** these copies against each other.

## The Universal Journal

S/4HANA stores line items from finance, controlling, asset accounting and the material ledger in **one place**: the table **ACDOCA** (the *Universal Journal*). Each journal entry line carries both the accounting view (account, amount) and the management view (cost centre, profit centre, segment, and so on).

Key fields of an ACDOCA line:

| Field | Meaning |
|---|---|
| `RLDNR` | Ledger |
| `RBUKRS` | Company code |
| `GJAHR` | Fiscal year |
| `BELNR` | Accounting document number |
| `DOCLN` | Line item of the document |
| `RACCT` | G/L account |
| `RCNTR`, `PRCTR` | Cost centre, profit centre |

Together `RLDNR + RBUKRS + GJAHR + BELNR + DOCLN` identify one line. The header information (who posted, when, document type) is still stored in **BKPF**.

Because there is one source, the old totals tables are no longer needed, and **FI and CO cannot disagree**. Many old tables still appear as **compatibility views** so older reports and code keep working, but the data really lives in ACDOCA.

## Ledgers

A **ledger** is a complete set of books. The **leading ledger** (usually `0L`) follows the group's main accounting standard. You can add **extension or additional ledgers** for a second standard, such as local GAAP next to IFRS, and they share the same journal. Different valuations per ledger are handled by ledger-specific postings.

## A worked journal entry

A company sells goods for ₹10,000 plus 18% GST and invoices the customer:

| Line | Account | Debit | Credit |
|---|---|---|---|
| 1 | Customer (Business Partner receivable) | ₹11,800 | |
| 2 | Sales revenue | | ₹10,000 |
| 3 | Output GST | | ₹1,800 |

Debits equal credits (₹11,800). In the Universal Journal each of these lines also carries the profit centre and other management dimensions, so a profit report by product line needs no extra reconciliation. When the customer later pays, the receivable is **cleared**: Dr Bank ₹11,800, Cr Customer ₹11,800.

## What changes at month end

| Before | In S/4HANA |
|---|---|
| Reconcile FI against CO | Not needed, they share one source |
| Run programs to build totals | Totals are calculated on demand |
| Separate asset reconciliation | Asset postings are in the same journal |

Close tasks are still needed (accruals, depreciation, foreign currency valuation), but the **reconciliation effort drops** a lot and reports can be run on live data.

> ⚠️ **Do not edit ACDOCA directly.** Financial documents are created by postings only. Direct database changes break audit trails and are not supported.

## Try it

Write the journal entry for these two events and check that debits equal credits:
1. Buying office supplies for ₹5,000 + 18% GST from a supplier on credit.
2. Paying that supplier in full from the bank.

(Hint: supplier is a credit, GST is a debit as input tax.)

## Key takeaways

- ACDOCA is the Universal Journal: one source for FI, CO, assets and material ledger.
- No reconciliation between FI and CO, and no need for totals tables.
- Ledgers let you keep several accounting standards in one journal.
- Every posting must balance: total debits = total credits.$md$,
  28
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 5, 1,
  'What is the Universal Journal in S/4HANA?',
  '["A newspaper for SAP users", "A single table (ACDOCA) holding financial and management accounting line items", "A report that prints journals", "An HR module"]', 1,
  'ACDOCA is the single source for finance, controlling, assets and material ledger line items.');
select public.seed_q('sap-s4hana-basics', 5, 2,
  'Why is reconciliation between FI and CO largely unnecessary now?',
  '["Controlling was removed", "Finance stopped using accounts", "Auditors no longer check", "Both views are stored in the same journal line"]', 3,
  'Since both the legal and the management view come from the same journal entry line, they cannot drift apart.');
select public.seed_q('sap-s4hana-basics', 5, 3,
  'A sale of 10,000 plus 18 percent GST is invoiced. What is the customer receivable line?',
  '["Credit 10,000", "Debit 10,000", "Credit 1,800", "Debit 11,800"]', 3,
  'The customer owes the total including tax: 10,000 + 1,800 = 11,800 debit to the receivable.');
select public.seed_q('sap-s4hana-basics', 5, 4,
  'What is the leading ledger?',
  '["The newest ledger", "The ledger that follows the main accounting standard of the group, commonly 0L", "A ledger for HR data", "A ledger that nobody can read"]', 1,
  'The leading ledger carries the primary accounting standard. Other ledgers can be added for additional standards.');

-- ---------------------------------------------------------------------
-- Lesson 6
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 6, 'Module 4 · Finance and processes', 'Procure-to-Pay and Order-to-Cash end to end',
  'The two core business processes, their documents, and the accounting entries behind every step.',
$md$## Why learn the end-to-end flows?

Almost every SAP project is built around two cycles. If you can narrate them with documents and accounting entries, you understand most of ERP.

## Procure-to-Pay (P2P): buying

| Step | Document | What happens | Accounting effect |
|---|---|---|---|
| 1. Need | **Purchase requisition** | An employee asks for something | None |
| 2. Order | **Purchase order (PO)** | Commitment to a supplier | None (a commitment only) |
| 3. Receive | **Goods receipt (GR)** | Goods arrive and stock increases | Dr Inventory, Cr GR/IR clearing |
| 4. Invoice | **Invoice receipt (IR)** | The supplier bills you | Dr GR/IR clearing, Cr Supplier |
| 5. Pay | **Payment** | You pay the supplier | Dr Supplier, Cr Bank |

**GR/IR** (goods receipt / invoice receipt) is a temporary balance sheet account. It holds the value of goods received but not yet invoiced. After step 4 it should be zero for that item, and any leftover points to a mismatch worth investigating.

The **three-way match** compares PO, goods receipt and supplier invoice (quantity and price). If they differ beyond tolerance the invoice is blocked for review, protecting the company from paying for goods it did not order or receive.

## Order-to-Cash (O2C): selling

| Step | Document | What happens | Accounting effect |
|---|---|---|---|
| 1. Enquiry/quote | **Inquiry, quotation** | Optional pre-sales | None |
| 2. Order | **Sales order** | Customer commitment, stock check (ATP) | None |
| 3. Ship | **Outbound delivery, goods issue** | Goods leave | Dr Cost of goods sold, Cr Inventory |
| 4. Bill | **Billing document** | Invoice is created | Dr Customer, Cr Revenue and tax |
| 5. Collect | **Incoming payment** | Customer pays | Dr Bank, Cr Customer (cleared) |

Notice that goods issue **reduces stock and records cost** while billing **records revenue and the receivable**. These are separate events and can happen on different days.

## The document flow

Every document stores a link to the one before it. In any sales order or purchase order, open the **document flow** to see the full chain: order, delivery, invoice, accounting document and payment. It is the quickest way to answer "what happened to this order?".

## What S/4HANA changes in logistics

- **One material document table (MATDOC)** replaces the older MKPF/MSEG pair, simplifying stock reporting. Old names still exist as compatibility views.
- **MRP Live** (material requirements planning) runs on the database and is much faster. In SAP GUI the transaction is `MD01N`.
- **Advanced ATP** (available-to-promise) checks stock availability with more flexible rules.
- Many steps have **Fiori apps**, such as managing purchase orders or sales orders, with live KPIs.

## A worked mini-case

Versuance buys 10 laptops at ₹50,000 each (₹5,00,000 total) from a supplier:

1. PO created for 10 laptops. No accounting yet.
2. GR posted for 10 laptops: Dr Inventory ₹5,00,000, Cr GR/IR ₹5,00,000.
3. Supplier invoice for ₹5,00,000 arrives: Dr GR/IR ₹5,00,000, Cr Supplier ₹5,00,000.
4. Payment: Dr Supplier ₹5,00,000, Cr Bank ₹5,00,000.

Final result: inventory up, bank down, GR/IR and the supplier account at zero. (Tax is left out for clarity. In practice input tax would be posted at invoice receipt.)

> ⚠️ **Mistake to avoid:** assuming a purchase order creates a liability. A PO is a commitment. The liability arises when the **invoice** is posted (and stock arises at goods receipt).

## Try it

In your own words, tell the O2C story of selling 50 chairs at ₹4,000 each, naming each document and its accounting entry (ignore tax). Then check: when is revenue recognised, and when is cost recognised?

## Key takeaways

- P2P: Requisition → PO → GR → IR → Payment. O2C: Order → Delivery/Goods issue → Billing → Payment.
- GR/IR is a clearing account between goods and invoice.
- Goods issue records cost, billing records revenue.
- Use the document flow to trace any transaction.$md$,
  30
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 6, 1,
  'What is the accounting entry when goods are received against a purchase order?',
  '["Dr Supplier, Cr Bank", "Dr Customer, Cr Revenue", "Dr Inventory, Cr GR/IR clearing", "No entry is ever made"]', 2,
  'Goods receipt increases inventory and credits the GR/IR clearing account until the invoice arrives.');
select public.seed_q('sap-s4hana-basics', 6, 2,
  'Which document records revenue and the customer receivable in O2C?',
  '["Sales order", "Billing document", "Outbound delivery", "Purchase requisition"]', 1,
  'The billing document creates the invoice and the accounting entry Dr Customer, Cr Revenue.');
select public.seed_q('sap-s4hana-basics', 6, 3,
  'What does the three-way match compare?',
  '["Purchase order, goods receipt and supplier invoice", "Three bank accounts", "Three company codes", "Three users"]', 0,
  'It checks that quantity and price on the PO, the goods receipt and the invoice agree before paying.');
select public.seed_q('sap-s4hana-basics', 6, 4,
  'A colleague asks "what happened to sales order 4500?" Which tool is quickest?',
  '["Asking IT to query tables", "Restarting the system", "The document flow of the order", "The launchpad theme"]', 2,
  'Document flow shows the chain of linked documents from the order through delivery, billing, accounting and payment.');

-- ---------------------------------------------------------------------
-- Lesson 7
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 7, 'Module 5 · Data and extension', 'Embedded analytics, CDS views and the data model',
  'How live reporting works, what a CDS view is, the I_, C_ and P_ naming layers, and how Fiori apps get their data.',
$md$## Reporting on live data

In older landscapes, operational data was copied overnight into a separate **data warehouse** (for example SAP BW) so reports would not slow the transactional system. S/4HANA can report **directly on live transactional data** because the in-memory database is fast enough. This is called **embedded analytics**.

You still use a warehouse for large cross-system, historical or planning scenarios, but everyday questions ("what is open for this customer right now?") are answered live.

## What is a CDS view?

A **CDS view** (Core Data Services) is a **definition of a business data set on top of database tables**, written once and reused everywhere. A CDS view might join several tables, rename cryptic fields into readable ones, add calculations and describe how the data should be shown.

Why it matters:

- **One definition**, many consumers: Fiori apps, analytics, APIs and ABAP code all read the same view.
- **Logic runs in the database** (code pushdown).
- Fields get **business names** instead of technical ones like `NETWR`.
- Access control can be attached to the view so users only see data they are allowed to.

A tiny example of the idea (you will meet real syntax in the ABAP course):

```abap
@EndUserText.label: 'Customers with readable names'
define view entity ZI_CustomerOverview
  as select from I_Customer
{
  key Customer,
      CustomerName,
      Country,
      CityName
}
where Country = 'IN'
```

Here `I_Customer` is a released SAP view. The custom view picks four fields and keeps only customers in India, and any app, API or report can now reuse that definition.

## The Virtual Data Model (VDM) and naming

SAP delivers thousands of CDS views in an organised layered structure called the **Virtual Data Model**. The name prefix tells you the layer:

| Prefix | Layer | Use |
|---|---|---|
| `I_` | **Interface** view | Stable, reusable business objects for building on. **Released** ones are safe for extensions. |
| `C_` | **Consumption** view | Prepared for a specific app or analytics query |
| `P_` | **Private** view | Internal building block of SAP, do not use directly |
| `A_` | **API** view | Exposed through an API |

The rule that protects upgrades: use **released** views only. Using private ones can break when SAP changes them.

## How a Fiori app gets its data

1. The user opens an app (the **UI**, built with SAP Fiori elements or SAPUI5).
2. The app calls an **OData service** (a standard web interface).
3. The service reads a **CDS view** (and for transactional apps uses **RAP**, see the ABAP course).
4. The CDS view reads the database tables.

Understanding this chain makes errors easy to place: wrong data points to the view, missing tile points to roles, slow screen points to the database or network.

## Analytics tools you will meet

- **KPI tiles** on the launchpad with live counts and values.
- **Analytical list pages** where you filter, drill down and chart.
- **Custom analytical queries**, built by key users on top of released views, so ad hoc reports do not need a developer.
- **Data export** of results to spreadsheets, subject to authorisation.

> ⚠️ **Authorisation still applies.** A powerful live report does not mean everybody may see everything. Access controls are checked at read time, so the same app can show different data to different users.

## Try it

In a training system, find the app named for browsing CDS views (often called *View Browser*). Search for a view such as `I_Customer` or `I_Product`. Open its field list and note: which field is the key, which fields are descriptions, and whether the view is released for use.

## Key takeaways

- Embedded analytics reports on live data without a separate copy.
- A CDS view is a reusable, database-side definition of a business data set.
- Prefixes I_ (interface), C_ (consumption), P_ (private), A_ (API) tell you how safe a view is to use.
- App → OData service → CDS view → tables is the data path.$md$,
  26
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 7, 1,
  'What is a CDS view?',
  '["A printer setting", "A reusable definition of a business data set on top of tables, evaluated in the database", "A type of login screen", "A backup file"]', 1,
  'CDS views describe data models once and are consumed by apps, analytics, APIs and code, with processing in the database.');
select public.seed_q('sap-s4hana-basics', 7, 2,
  'You find a view named P_SomeInternalView. What should you do?',
  '["Avoid building on it: P_ views are private building blocks of SAP and may change", "Build your extension on it, it is fine", "Delete it", "Rename it to I_"]', 0,
  'Private views are internal to SAP. Build on released interface views for upgrade safety.');
select public.seed_q('sap-s4hana-basics', 7, 3,
  'What is the correct order of the data path for a typical Fiori app?',
  '["Tables, CDS view, OData service, app", "App, tables, OData service, CDS view", "OData service, app, tables, CDS view", "App, OData service, CDS view, tables"]', 3,
  'The app calls an OData service, which reads CDS views, which read the database tables.');
select public.seed_q('sap-s4hana-basics', 7, 4,
  'What is the main benefit of embedded analytics?',
  '["It removes all security", "Reports run on live transactional data without a separate overnight copy", "It needs no database", "It prints faster"]', 1,
  'Because the database is fast, many reports can run directly on current data, with authorisations still enforced.');

-- ---------------------------------------------------------------------
-- Lesson 8
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 8, 'Module 5 · Data and extension', 'Extensibility, clean core, migration paths and your roadmap',
  'How to extend S/4HANA without breaking upgrades, the three migration approaches, and where each SAP role fits.',
$md$## The clean core principle

A **clean core** means keeping the standard SAP system as close to delivered as possible, and putting company-specific needs in **separate, controlled extensions** that use only released interfaces. The payoff: upgrades are quicker, cheaper and less risky, and new SAP features can be adopted with fewer conflicts.

The opposite is a heavily **modified** system, where SAP's own code was changed. Every upgrade then needs a long project to re-apply those changes.

## Ways to extend

| Approach | Who does it | Where it runs | Good for |
|---|---|---|---|
| **Key-user (in-app) extensibility** | Business/key users, no code | Inside S/4HANA | Custom fields, simple logic, extra UI fields, custom analytical queries |
| **Developer extensibility (ABAP Cloud, "on-stack")** | ABAP developers | Inside S/4HANA, using only released objects | Tightly coupled extensions and custom logic that need to run with the transaction |
| **Side-by-side extensibility** | Developers | On **SAP Business Technology Platform (BTP)** | Independent apps, integrations, new apps that call S/4HANA through APIs and events |
| **Classic ABAP development** | ABAP developers | Inside private/on-premise S/4HANA | Existing custom code; still possible, but governed by clean-core rules |

A good rule of thumb: **try standard first, then key-user, then ABAP Cloud, then side-by-side**, and avoid classic modifications.

## Migration paths: how a company gets to S/4HANA

| Path | What it means | Fit |
|---|---|---|
| **Greenfield (new implementation)** | Start fresh, redesign processes, load only needed data | Companies that want to simplify and can afford a bigger change project |
| **Brownfield (system conversion)** | Convert the existing ECC system in place, keeping configuration and history | Companies that want continuity and shorter timelines |
| **Selective data transition (bluefield)** | Combine: new design or select scope, move chosen data and history | Complex companies with specific needs |

Typical tools and steps in a conversion:

- **SAP Readiness Check** and the **Simplification Item Catalog** show what changes and what must be adapted.
- **Custom code analysis** (ABAP Test Cockpit checks and the custom code migration tooling) finds code that must be changed.
- **Software Update Manager (SUM)** with the **Database Migration Option (DMO)** performs the technical conversion and move to HANA.
- **Data migration** for new implementations uses SAP's migration content and tools to load master and open transactional data.
- Business testing, user training and a cut-over plan decide success as much as the technology does.

> ⚠️ **The technology rarely fails projects. People and data do.** Unclear scope, poor master data and too little user training are the usual root causes.

## Roles in an SAP project

| Role | What they do |
|---|---|
| **Functional consultant** (FI/CO, MM, SD, and so on) | Designs and configures processes, writes specifications, tests |
| **ABAP / BTP developer** | Builds reports, interfaces, extensions, Fiori apps |
| **Basis / technical administrator** | Runs the system: installation, performance, transports, security |
| **Key user / business analyst** | Knows the business process, tests and trains colleagues |
| **Project manager / solution architect** | Plans scope, risk and overall design |

## Your learning roadmap

1. **This course**: the full picture of S/4HANA.
2. **Pick a path:** a functional area (for example finance and insurance collections: see the FS-CD course here) or the developer path (see the ABAP course here).
3. **Get hands-on**: use a training or sandbox system and repeat each process end to end.
4. **Learn the language of projects**: requirements, fit-gap, test cases, cut-over.
5. **Consider certification** once you have practised. SAP offers role-based certifications for consultants and developers.

## Try it

For each requirement, choose the extension approach and say why:
1. Add a "Delivery instructions" field to sales orders, filled by key users.
2. A new app for field agents that uses S/4HANA data via an API.
3. A rule inside purchasing that must run during the same transaction and needs custom validation logic.

(Suggested: 1 key-user, 2 side-by-side on BTP, 3 ABAP Cloud on-stack.)

## Key takeaways

- Clean core = standard stays untouched; extend through released interfaces.
- Prefer key-user, then ABAP Cloud, then side-by-side, and avoid modifications.
- Migration paths: greenfield, brownfield and selective data transition.
- Projects succeed on scope, data quality and training as much as on technology.$md$,
  28
from public.courses c where c.slug = 'sap-s4hana-basics'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-s4hana-basics', 8, 1,
  'What is the main goal of a clean core?',
  '["To delete all custom features", "To use only SAP GUI", "To avoid cloud systems", "To keep the standard system unmodified and extend through released, upgrade-safe interfaces"]', 3,
  'Clean core keeps upgrades fast and low-risk by separating extensions from SAP standard.');
select public.seed_q('sap-s4hana-basics', 8, 2,
  'A company wants to keep its current configuration and history and convert the existing ECC system in place. Which path is this?',
  '["Greenfield", "Side-by-side", "Brownfield system conversion", "Key-user extensibility"]', 2,
  'Brownfield converts the existing system, keeping configuration and history, unlike greenfield which starts fresh.');
select public.seed_q('sap-s4hana-basics', 8, 3,
  'A business user needs a new custom field on a sales order and no developer is available. Which approach fits first?',
  '["Modify SAP standard code", "Key-user (in-app) extensibility", "Build a new BTP application", "Rewrite the order process"]', 1,
  'Key-user extensibility lets business users add fields and simple logic without code.');
select public.seed_q('sap-s4hana-basics', 8, 4,
  'Which role is responsible for installation, performance, transports and system security?',
  '["Key user", "Functional consultant", "Basis / technical administrator", "Sales manager"]', 2,
  'Basis administrators run the technical system landscape.');
