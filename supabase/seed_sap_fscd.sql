-- =====================================================================
-- Course: SAP FS-CD Collections and Disbursements (8 lessons, 32 quiz questions)
-- Run AFTER schema.sql. Safe to re-run: existing rows are left untouched.
-- =====================================================================

insert into public.courses
  (slug, title, subtitle, description, level, duration_label, emoji, accent, outcomes, faqs, is_published, sort_order)
values (
  'sap-fscd-collections-disbursements',
  'SAP FS-CD: Collections and Disbursements for Insurance',
  'How an insurer collects premiums and pays claims, commissions and refunds in SAP: master data, documents, payment lots, clearing, payment runs, dunning, returns and month-end integration.',
  $t$A practical guide to SAP Collections and Disbursements (FS-CD), the subledger that handles an insurance company's money in and out. You will follow the full lifecycle of a premium and a claim payment, from the business partner and contract account through posting, incoming payments, clearing, outgoing payments, dunning, returns and the link to the general ledger. Each lesson explains the business reason first, then the SAP objects and transactions, then gives worked examples with numbers, common mistakes, a hands-on exercise and a quiz. The course is built for functional consultants, finance and operations staff, testers and analysts who work with, or are about to join, an insurance SAP project.$t$,
  'Intermediate',
  'About 3 weeks',
  '💳',
  'peach',
  array[
    'Explain what FS-CD is, how it builds on Contract Accounts Receivable and Payable (FI-CA), and why insurers use it instead of classic accounts receivable',
    'Describe and set up the master data: business partner, insurance object, contract account and relationships',
    'Read an FS-CD document: business partner items, general ledger items, main and sub transactions',
    'Process incoming payments with payment lots, understand assignment, interim and on-account postings',
    'Explain clearing control, clearing categories and variants, and manual clearing and reset',
    'Run and explain the payment program for disbursements: claims, refunds and commissions',
    'Describe dunning (by dunning procedure and by collection strategy), locks, collection agencies and write-offs',
    'Process returns and reconcile FS-CD with the general ledger at month end, and walk through an end-to-end scenario'
  ],
  $j$[
    {"q": "Is this only for insurance companies?", "a": "FS-CD is the insurance version of Contract Accounts Receivable and Payable (FI-CA). The same ideas appear in utilities, telecoms and other high-volume billing industries, so the concepts transfer. The examples here are insurance."},
    {"q": "Do I need to know finance already?", "a": "Basic ideas (debit and credit, invoice and payment) are explained as we go. If you have done the SAP S/4HANA Basics course in this Learning Hub, you will find it easier."},
    {"q": "Why do transaction codes and menus differ in my system?", "a": "FS-CD runs on different releases and editions, and SAP adds Fiori apps over time. The lessons give classic transaction codes as anchors. Always confirm the exact menu or app in your own system and release."},
    {"q": "Where can I practise?", "a": "Ask your project lead for a training or sandbox system with FS-CD configured. Never practise in a live system with real customer or policy data."}
  ]$j$::jsonb,
  true,
  -10
)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------
-- Lesson 1
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 1, 'Module 1 · Foundations', 'Insurance money flows and where FS-CD fits',
  'Premiums in, claims and commissions out: the end-to-end picture, the role of a subledger and why FS-CD exists.',
$md$## The money story of an insurance company

An insurer is, financially, a business with **a lot of small movements of money in both directions**:

| Money in (collections) | Money out (disbursements) |
|---|---|
| Premiums from policyholders | Claim payments to claimants and repairers |
| Premium instalments | Refunds of overpaid or cancelled premiums |
| Payments from brokers who collected on the insurer's behalf | Commissions to agents and brokers |
| Recoveries (salvage, subrogation) | Reinsurance settlements and other payments |

FS-CD (**Collections and Disbursements**) is the SAP component that handles both directions, for millions of policies, accurately and fast.

## Where FS-CD sits in the insurance landscape

| System | Job | Hands over to FS-CD |
|---|---|---|
| **Policy administration** | Creates and changes policies, calculates premiums | "Bill this customer 12,000 for this policy" |
| **Claims management** | Assesses claims and approves payments | "Pay this claimant 80,000" |
| **Commission management** | Calculates what agents earn | "Pay this broker 1,500" |
| **FS-CD** | Posts the receivables and payables, collects, pays, chases, clears | Posts to the general ledger |
| **General ledger (FI)** | The legal books and financial statements | |

FS-CD does **not** decide the premium or approve the claim. It does the **financial processing** after other systems decide. The hand-over can be through interfaces, batch files or enterprise services (a business function exists for transferring collection and disbursement orders for premiums, commissions, reimbursements, salvage and expenses).

## FS-CD is built on FI-CA

FS-CD is based on the functions of **Contract Accounts Receivable and Payable (FI-CA)**, which SAP extended for the needs of insurance. The documentation and configuration of FS-CD sit on top of FI-CA, with insurance-specific additions. Practically that means:

- You will see **FI-CA transaction codes** (`FPE1`, `FP05`, `FPY1`) in FS-CD projects.
- The implementation guide for FS-CD follows the FI-CA guide with insurance enhancements. A shortcut to open the FI-CA configuration is the transaction `FICAIMG`.

> SAP and its partners continue to develop and position this solution, including under the **SAP Fioneer** brand for insurers. Check which product and release your project actually runs.

## Why not just use ordinary accounts receivable?

| | **Classic accounts receivable (FI-AR)** | **FS-CD (FI-CA)** |
|---|---|---|
| **Volume** | Designed for thousands of invoices | Designed for **millions** of open items, with mass runs and parallel processing |
| **Structure** | Customer account | **Business partner → contract account → items**, so one person can have several accounts |
| **Direction** | Receivables and payables in separate worlds | **Both** receivables and payables on the same contract account |
| **Payment handling** | Basic | Payment lots, returns, clearing rules, collection strategies, payment plans |
| **Insurance concepts** | None | Insurance objects, broker collections, commissions, deposits |

Example: Priya has a motor policy and a health policy, pays one by direct debit and the other by card, and has also received a claim refund. In FS-CD she is **one business partner** with two **contract accounts** (different payment methods), and the refund is a payable item that can be **offset** against a premium she owes.

## The FS-CD lifecycle in one picture

1. **Master data**: business partner, contract account, insurance object (lesson 2).
2. **Posting**: receivables and payables arrive from the source systems (lesson 3).
3. **Incoming payments** are loaded and assigned (lesson 4).
4. **Clearing** matches payments to items (lesson 5).
5. **Outgoing payments** pay claims, refunds, commissions (lesson 6).
6. **Dunning** chases overdue items (lesson 7).
7. **Returns, write-offs and reconciliation** with the general ledger (lesson 8).

## Try it

Draw the money flow for this story and label which items are collections and which are disbursements: *Arjun buys car insurance for 18,000 paying in two instalments. He has an accident, and the insurer pays the garage 60,000. The broker who sold the policy earns a 5% commission.* Which system decides each amount, and which does the financial processing?

## Key takeaways

- FS-CD handles the money side of insurance in both directions: collections and disbursements.
- Other systems decide amounts. FS-CD posts, collects, pays and chases.
- FS-CD is based on FI-CA and extended for insurance.
- Business partner → contract account structure allows one person many accounts and offsets between receivables and payables.$md$,
  25
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 1, 1,
  'What does FS-CD mainly handle?',
  '["Calculating premiums and deciding claims", "The financial processing of money in and out: collections and disbursements", "Human resources", "Warehouse stock"]', 1,
  'Premium and claim decisions are made in other systems. FS-CD posts, collects, pays and chases the money.');
select public.seed_q('sap-fscd-collections-disbursements', 1, 2,
  'FS-CD is based on which SAP component?',
  '["Material Management", "Contract Accounts Receivable and Payable (FI-CA)", "Plant Maintenance", "Project Systems"]', 1,
  'FS-CD uses the FI-CA subledger functions and extends them for insurance.');
select public.seed_q('sap-fscd-collections-disbursements', 1, 3,
  'Why is FS-CD better suited to insurers than classic accounts receivable?',
  '["It handles very high volumes and keeps receivables and payables for a partner across several contract accounts", "It is cheaper to print", "It has fewer fields", "It only supports one currency"]', 0,
  'FS-CD is designed for mass processing and for the business partner and contract account structure insurers need.');
select public.seed_q('sap-fscd-collections-disbursements', 1, 4,
  'Which of these is a disbursement?',
  '["A premium paid by a customer", "A payment received from a broker", "A premium instalment", "A claim payment to a garage"]', 3,
  'Disbursements are outgoing payments such as claims, refunds and commissions.');

-- ---------------------------------------------------------------------
-- Lesson 2
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 2, 'Module 2 · Master data', 'Master data: business partner, insurance object and contract account',
  'The three master data objects that every FS-CD posting depends on, how they relate, and the data that controls payments and dunning.',
$md$## The three building blocks

Everything in FS-CD hangs on three connected objects:

| Object | What it is | Example |
|---|---|---|
| **Business partner (BP)** | A person or organisation: policyholder, claimant, broker, agent, garage | Priya Sharma |
| **Insurance object** | The thing the money relates to: a policy, a claim, a broker contract | Motor policy P-1001 |
| **Contract account** | The financial account that **collects the items** and holds the payment and dunning rules | Contract account 4000001234 |

A simple picture: the **business partner** is *who*, the **insurance object** is *what*, and the **contract account** is *how the money is handled*.

## The business partner

The BP is created in transaction `BP` (the central S/4HANA partner transaction) and holds:

- **General data**: name, address, communication, identification numbers.
- **Bank details**: needed to collect by direct debit and to pay out.
- **Roles**: for FS-CD, the BP must have the roles that make it a valid debtor, creditor, payer, payee or correspondence recipient for billing, collections and disbursements.

Quality of this data matters enormously. A wrong bank account means a failed direct debit or a claim paid to the wrong place.

## The insurance object

The insurance object links financial items to the business contract. Typical categories:

| Category | Meaning |
|---|---|
| **10** | Insurance contract (policy) |
| **20** | Broker contract (a third-party collection agreement) |
| **30** | Commission contract |
| **40** | Claim number |
| **50** | Deposit contract |

(Your project configures categories, so confirm the exact list in your system's configuration.)

## The contract account

The contract account is the **heart of FS-CD**. It is created with transaction `CAA1` (change `CAA2`, display `CAA3`). Key facts:

- A contract account **always relates to at least one business partner**. The main one has the relationship **"is holder"**. Other partners can be linked with a relationship such as "is other partner" (for example a co-payer).
- It carries the **control data**:
  - **Payment data**: incoming and outgoing payment methods, bank details, alternative payer or payee, payment conditions.
  - **Dunning data**: the **dunning procedure** that decides how overdue items are chased.
  - **Clearing data**: the **clearing category**, which affects how payments are matched.
  - **Correspondence data**: how and where letters are sent.
  - **Account determination** and **locks**.
- It has a **category** (the contract account category) that groups accounts with similar behaviour, for example "private customers" versus "brokers".
- It can have an **outside account view** setting, which is a criterion for grouping items when invoicing and in the payment program.

The relationships are **many-to-many**: one BP can hold several contract accounts, and one contract account can have several related BPs (holder, other partners).

## Why separate contract accounts matter

Because rules live on the account, you can give Priya's **motor** policy a monthly card payment with a short dunning procedure and her **home** policy an annual bank transfer with a longer one, without conflicts. Items are also grouped per contract account in the payment program, so she receives one payment for items of the same account, not a confused bundle.

## Data you must get right

| Mistake | Effect |
|---|---|
| Missing or wrong bank details | Direct debits return, claim payments fail |
| No dunning procedure on the account | Overdue items never get chased |
| Wrong payment method | Customers paid by cheque instead of transfer, or the reverse |
| Duplicate BPs for one person | Split balances, duplicate letters, wrong offsets |

> ⚠️ **Master data errors repeat in every posting.** Test master data creation very carefully, and fix errors at the source rather than correcting hundreds of documents afterwards.

## Try it

Set up on paper (or in a sandbox) the master data for this case: *Meera owns a health policy paid annually by bank transfer and a two-wheeler policy paid monthly by direct debit. Her husband Karan is also named as a second payer on the health account.* Write down: how many business partners, how many contract accounts, their payment methods, and the relationships (holder or other partner) for each.

## Key takeaways

- Business partner = who. Insurance object = what. Contract account = how the money is handled.
- A contract account always has at least one BP relationship, with a holder.
- Payment, dunning and clearing rules live on the contract account.
- Clean master data prevents most downstream problems. Use `BP` and `CAA1/CAA2/CAA3`.$md$,
  30
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 2, 1,
  'What is the relationship category of the main business partner of a contract account?',
  '["Is clearing", "Is deleted", "Is holder", "Is a plant"]', 2,
  'Every contract account needs at least one partner with the relationship is holder.');
select public.seed_q('sap-fscd-collections-disbursements', 2, 2,
  'Which master data object carries the payment, dunning and clearing control data?',
  '["Business partner address", "Plant", "Material", "Contract account"]', 3,
  'The contract account holds the rules that control how its items are paid, chased and cleared.');
select public.seed_q('sap-fscd-collections-disbursements', 2, 3,
  'Which transaction code displays a contract account?',
  '["CAA1", "CAA3", "FP05", "FPY1"]', 1,
  'CAA1 creates, CAA2 changes and CAA3 displays a contract account.');
select public.seed_q('sap-fscd-collections-disbursements', 2, 4,
  'In the insurance object categories, what does category 40 represent?',
  '["Policy", "Broker contract", "Claim number", "Deposit contract"]', 2,
  'Typical categories are 10 policy, 20 broker contract, 30 commission contract, 40 claim number and 50 deposit contract.');

-- ---------------------------------------------------------------------
-- Lesson 3
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 3, 'Module 3 · Documents and accounts', 'Posting documents, transactions and general ledger integration',
  'How a receivable or payable is recorded, what a document contains, main and sub transactions, reconciliation keys and reversals.',
$md$## What is an FS-CD document?

When an invoice, a claim payable or any financial item is posted, FS-CD creates a **document**. Unlike a plain GL entry, an FS-CD document has **two kinds of lines**:

| Line type | What it holds | Example |
|---|---|---|
| **Business partner items** | The receivable or payable **per contract account**. These are the **open items** that get cleared later | Priya owes 12,000 on contract account 4000001234 |
| **General ledger items** | The accounting offset: revenue, expense, tax | Premium income 10,170 and output tax 1,830 |

The **business partner items** are stored with all the data needed for payment and dunning (due date, payment method, dunning procedure, contract account). The totals for the receivable account reach the general ledger through a **reconciliation key** (more below), so the general ledger holds summarised numbers while FS-CD holds the detail.

In the database, the document header is in table `DFKKKO`, business partner items in `DFKKOP` and general ledger items in `DFKKOPK`. When developers talk about the item structure they say `FKKOP`.

## Main and sub transactions: the key to account determination

Every line carries a **main transaction** and a **sub transaction**. Together they say *what the money is* and decide **which GL account it posts to**.

| Main transaction (example) | Sub transaction (example) | Meaning |
|---|---|---|
| Premium | Motor | A premium for a motor policy |
| Premium | Health | A premium for a health policy |
| Claim payment | Own damage | A payment under a claim |
| Commission | Broker | A commission payable |

You configure in the implementation guide: *main transaction + sub transaction + company code (and other keys) → GL accounts for revenue, receivable and so on*. When business changes ("we want a separate account for health premiums") you usually add a sub transaction, not a new program.

## Creating a document manually

- `FPE1` creates a document, `FPE2` changes it and `FPE3` displays it.
- In real projects most documents arrive **automatically** from policy, claims and commission systems through interfaces. Manual posting is used for corrections and testing.

Important header and item data:

| Field | Meaning |
|---|---|
| Document type | The kind of document (for example invoice, payment) |
| Posting date / document date | When the posting is made / when the business event happened |
| Contract account, business partner | Whose account the item is on |
| Main and sub transaction | What it is |
| Due date | When payment is expected |
| Amount | With sign: receivables positive, credits negative |
| Reconciliation key | Which batch this belongs to for general ledger transfer |

## The reconciliation key and GL transfer

Millions of detail items cannot post individually to the general ledger. FS-CD collects them under a **reconciliation key**, which groups documents posted in a period by user or process. A **transfer** program then posts the **totals** of each key to the general ledger. After that the FS-CD detail and the GL summary can be **reconciled**: the receivable account balance in the GL should equal the sum of the open items in FS-CD.

This is also how payments reach the general ledger: the clearing of receivables in FS-CD is transferred to the GL once the reconciliation key is transferred.

> ⚠️ **If a GL receivable balance and the FS-CD open items disagree**, the first things to check are reconciliation keys that were **not yet transferred**, keys that were **closed late**, and manual postings straight to the reconciliation account.

## Looking at an account

- `FPL9` shows the **account balance** of a business partner or contract account: open items, the balance and links to documents.
- SAP Fiori apps such as the **Business Partner Financial Overview** give a 360-degree view of balances, master data and documents for a partner.

## Corrections: reversal versus transfer posting

| Situation | Tool |
|---|---|
| A document was wrong and should not exist | **Reverse** it (`FP08`; mass reversal `FP08M`) |
| An item is on the wrong account but the business event happened | **Transfer posting** (`FP40`) moves the item to the right account |
| Items need clearing or de-clearing by hand | **Account maintenance** `FP06`, **reset clearing** `FP07` |

Never delete or overwrite: financial documents are corrected by **new documents** so the audit trail stays complete.

## Worked example

A 12,000 annual premium with 18% GST included:

| Line | Item | Debit | Credit |
|---|---|---|---|
| BP item | Receivable, contract account 4000001234, due in 14 days | 12,000 | |
| GL item | Premium income | | 10,169.49 |
| GL item | Output GST | | 1,830.51 |

In FS-CD the first line is **the open item** that will later be paid, chased or written off. The two GL lines are posted to the GL by the reconciliation-key transfer together with every other document of the batch, and the receivable total goes to the **reconciliation account**.

## Try it

For a claim payable of 80,000 to a garage (assume no tax): write which lines the document would have (business partner item and GL item), their sides (debit or credit), and what main and sub transaction you would expect. Then explain in one sentence when this item will reach the general ledger.

## Key takeaways

- A document has business partner items (open items) and GL items (the offset).
- Main and sub transactions determine accounts and meaning. Use `FPE1/FPE2/FPE3` for documents and `FPL9` for balances.
- The reconciliation key transfers totals to the GL. Reconcile the open items against the GL account.
- Correct with reversal (`FP08`) or transfer posting (`FP40`), never by deleting.$md$,
  35
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 3, 1,
  'What are business partner items in an FS-CD document?',
  '["Only the tax lines", "Printer settings", "The bank file", "The receivable or payable lines held per contract account, which are the open items"]', 3,
  'Business partner items hold the open receivable or payable per contract account. GL items hold the offsetting accounting lines.');
select public.seed_q('sap-fscd-collections-disbursements', 3, 2,
  'What do the main transaction and sub transaction determine?',
  '["The colour of the screen", "The user password", "The business partner name", "The meaning of the item and the general ledger accounts it posts to"]', 3,
  'They identify what the money is and drive account determination.');
select public.seed_q('sap-fscd-collections-disbursements', 3, 3,
  'What is the purpose of the reconciliation key?',
  '["To lock the contract account", "To group documents so their totals can be transferred to the general ledger and reconciled", "To encrypt documents", "To print letters"]', 1,
  'Totals per reconciliation key are transferred to the GL, so the GL holds summaries while FS-CD holds detail.');
select public.seed_q('sap-fscd-collections-disbursements', 3, 4,
  'An item was posted to the wrong contract account but the business event is real. What is the right correction?',
  '["Delete the document", "Use a transfer posting (FP40) to move the item", "Ignore it", "Reverse the whole company code"]', 1,
  'A transfer posting moves the item to the correct account while keeping the document trail. Reversal is for documents that should not exist.');

-- ---------------------------------------------------------------------
-- Lesson 4
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 4, 'Module 4 · Collections', 'Incoming payments and payment lots',
  'How money received from customers and brokers enters FS-CD, what a payment lot is, and what happens when a payment cannot be assigned.',
$md$## Where incoming payments come from

| Channel | How it reaches FS-CD |
|---|---|
| **Bank statement** (electronic) | Uploaded; the system creates payment lots from the incoming lines |
| **Direct debit** | **Company-initiated**: FS-CD sends the debit through the payment run and the bank collects |
| **Cheque** | Entered into a **check lot** |
| **Cash desk / counter** | Posted at the **cash desk** (`FPCJ`) |
| **Payment card** | Via payment card processing |
| **Payment order / transfer** | Through a payment order lot |

The two directions of payment initiation matter:

- **Customer-initiated**: the customer pays and the money arrives (bank transfer, cheque, cash). You must **find out what it pays**.
- **Company-initiated**: FS-CD triggers it (direct debit or card). The system already knows which items it is collecting.

## The payment lot

Incoming payments are processed in **lots**: a lot is a **batch of payments** handled together. Each lot has a lot number and passes through states.

| Step | What happens |
|---|---|
| 1. **Create** | Manually (`FP05`) or automatically from a bank statement upload |
| 2. **Maintain** | Add, correct or delete payment items while the lot is open |
| 3. **Close** | The lot is ready, no more changes |
| 4. **Post** | The system assigns each payment to items, clears them and creates the documents. After this, the reconciliation key transfer moves totals to the GL |

Transaction `FP05` creates and processes payment lots. `FPB7` is used to select payments, returns and payment orders that were imported into the **bank data memory**, and to transfer them into a payment, returns or payment order lot. A **returns lot** (lesson 8) is processed in the same pattern for payments that fail.

> ⚠️ **A lot can be posted only after it is closed.** If a posting does not run, check whether the lot is still open or contains errors.

## How a payment finds its items: selection categories

A payment item identifies *what it pays* with a **selection category** and a **selection value**:

| Selection category | Meaning | Example value |
|---|---|---|
| **G** | Business partner | Partner 100234 |
| **K** | Contract account | Contract account 4000001234 |

A customer who writes the contract account on the transfer reference gets **instant assignment**. Customers who write only a name get **manual work**. This is why insurers print the contract account or a payment reference clearly on every invoice. Other fields in the item structure can also be used to select open items, for example the **document number** or **contract**.

## What if the payment cannot be assigned?

The system never loses money. If it cannot assign a payment cleanly, it **parks** it:

| Situation | Where it goes |
|---|---|
| The contract account is known but the specific item is not | **Post on account**: a credit on the contract account |
| The contract account cannot be determined | **Interim (clarification) account**: waits for someone to investigate |
| Payment is more than owed | The excess becomes a **credit** (an item the customer is owed) |
| Payment is less than owed | Partial clearing, and the remainder stays open (subject to tolerances) |

A **clarification worklist** lets the team find the right customer (phone call, bank enquiry) and then **transfer** the payment to the right account. An aged clarification account is a classic audit and operational problem: monitor it.

## A worked example

On Monday the bank statement shows three lines:

1. **₹12,000**, reference "4000001234". The contract account is found. The item for 12,000 is cleared. ✔
2. **₹5,000**, reference "Sharma". No contract account. It goes to the interim account. Someone searches by amount and name and finds the policy. The payment is transferred to the right account the same day.
3. **₹14,000** from a customer owing 12,000. 12,000 is cleared and the 2,000 stays as a credit on the account, which can be refunded or offset against the next premium.

## Brokers and collections on behalf

Insurers often work with **brokers** who collect the premium from the customer and forward it. FS-CD supports **broker collections**: items are tracked on the broker's contract account (insurance object category 20), the broker's remittance clears them, and the **commission** is handled as a separate payable. This is a typical scenario for tests: remittance covering many policies, with partial payments and differences.

## Try it

Design three test cases for incoming payments in a sandbox: (1) exact payment with the right contract account, (2) an unassignable payment, (3) an overpayment. For each, write the expected result (which account, which status, what remains open).

## Key takeaways

- Payments arrive via bank statements, cheques, cash desk, cards, or company-initiated debits.
- Payments are processed in **lots**: create, maintain, close, post (`FP05`).
- Selection categories **G** (partner) and **K** (contract account) tell the system what to pay.
- Unassigned money goes to **on-account** or **interim/clarification** accounts, never lost, but it must be worked.$md$,
  35
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 4, 1,
  'Which transaction creates and processes a payment lot?',
  '["CAA1", "FPY1", "FP05", "FP09"]', 2,
  'FP05 handles payment lots. FP09 handles returns lots and FPY1 the payment run.');
select public.seed_q('sap-fscd-collections-disbursements', 4, 2,
  'A payment arrives with no usable reference, so the contract account cannot be determined. Where does it go?',
  '["An interim (clarification) account until someone finds the right account", "It is deleted", "The company code is closed", "It is posted as revenue"]', 0,
  'Unassigned payments are parked on an interim account and worked through clarification, so the money is never lost.');
select public.seed_q('sap-fscd-collections-disbursements', 4, 3,
  'What does selection category K mean in a payment lot item?',
  '["Contract account", "Business partner", "Check number", "Bank key"]', 0,
  'G selects by business partner and K selects by contract account.');
select public.seed_q('sap-fscd-collections-disbursements', 4, 4,
  'A customer owing 12,000 pays 14,000. What is the normal result?',
  '["The payment is rejected", "14,000 is written off", "12,000 is cleared and 2,000 remains as a credit on the account", "The customer is dunned"]', 2,
  'The open item is cleared, and the overpayment stays as a credit that can be refunded or offset.');

-- ---------------------------------------------------------------------
-- Lesson 5
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 5, 'Module 4 · Collections', 'Clearing: matching items to payments',
  'What clearing is, clearing control, clearing categories and variants, partial payments and how to clear or reset by hand.',
$md$## What is clearing?

Every receivable or payable in FS-CD is an **open item**, and **every open item must be cleared at some point**. Clearing means: "this item no longer exists as open, because something settled it".

Various business processes lead to clearing:

| Cleared by | Example |
|---|---|
| **Payment** | The customer pays the premium, or the insurer pays a claim |
| **Reversal** | The item was wrong and is reversed |
| **Offsetting** | A credit (refund owed to the customer) is set against a debit (premium they owe) |
| **Write-off** | The company gives up on collecting the item (lesson 7) |

Clearing creates a **clearing document**, and the cleared items are marked with the clearing date and the document that cleared them.

## Why clearing needs rules

A real account may contain many items at once: three unpaid instalments, a credit from an old refund, a premium for another policy. When a payment of 25,000 arrives, **which items should it clear, and in which order**? Clearing control answers this.

## Clearing control

Three concepts work together:

| Concept | What it defines | Where you see it |
|---|---|---|
| **Clearing type** | The **business transaction** that is clearing, for example payment lot, payment at the cash desk, periodic invoicing | Passed by the process |
| **Clearing category** | The **reference to the contract account**: a code stored on the account, so different customer groups can have their own rules | Contract account |
| **Clearing variant** | The detailed rule set: which **selection fields** to use, the **sort order** (for example oldest due date first), whether partial clearing is allowed and **how to group items** | Configuration |

Put plainly: the **clearing type + clearing category** point to a **clearing variant**, and the variant decides *which items a payment clears, and in which order*.

Common rules in variants:

- Clear by **due date, oldest first**.
- Clear **only exactly matching amounts** for some partners (no partial clearing).
- **Group** items by contract, by contract account or by partner.
- Allow **tolerances** so a difference of a few rupees does not leave an open item.

## Worked example: partial clearing

A contract account has three open premium instalments of 4,000 each, due on 1 Jan, 1 Feb and 1 Mar, and the customer pays 9,000.

With a "**oldest first, partial allowed**" variant:

| Item | Before | Cleared | After |
|---|---|---|---|
| 1 Jan | 4,000 | 4,000 | 0 |
| 1 Feb | 4,000 | 4,000 | 0 |
| 1 Mar | 4,000 | 1,000 | 3,000 open |

With "**only whole items**" the payment would clear Jan and Feb and leave **1,000 as a credit on account**. Which variant is right is a business decision, and a typical FS-CD design workshop topic.

## Manual clearing and resetting

Sometimes people must intervene.

| Transaction | Purpose |
|---|---|
| `FP06` | **Account maintenance**: view all open items of a business partner or contract account, select items and clear them manually |
| `FP07` | **Reset clearing**: undo a clearing, which brings the items back to open |
| `FP40` | **Transfer posting** to move items between accounts |

> ⚠️ **Resetting a clearing has consequences.** The cleared items return to open, so dunning can start again and balances change. Reset only with a reason, and check the effect on dunning and on the GL transfer.

## Credits and offsets

A **credit** (money owed *to* the customer, such as a refund) and a **debit** (money owed *by* the customer) on the same contract account can **clear each other**. This is why a customer who is due a 2,000 refund and owes a 12,000 premium may simply be asked for 10,000. Many insurers use this to reduce payments in both directions.

## What to check when clearing does not behave

1. What is the **clearing category** on the contract account?
2. Which **clearing variant** is found for this clearing type and category?
3. Are items **locked** (clearing lock) or **disputed**?
4. Are the items in the **same currency** and the same grouping?
5. Do the amounts fall inside the **tolerance** limits?

## Try it

For the account above (three instalments of 4,000, payment of 9,000), write what you would expect to see for each of three variants: (a) oldest first with partial clearing, (b) whole items only, (c) clear by contract only. Then explain which one the customer service team would prefer, and why.

## Key takeaways

- Every open item is cleared by payment, reversal, offset or write-off.
- Clearing type + clearing category lead to a clearing variant, which decides which items a payment clears.
- `FP06` clears manually, `FP07` resets clearing, `FP40` transfers items.
- Credits and debits on one account can offset each other.$md$,
  30
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 5, 1,
  'What decides which open items a payment clears, and in which order?',
  '["The weather", "The clearing variant, found via the clearing type and clearing category", "The company code name", "The user logon language"]', 1,
  'Clearing control uses the clearing type and the account clearing category to find a variant with the selection and sorting rules.');
select public.seed_q('sap-fscd-collections-disbursements', 5, 2,
  'Which transaction undoes a clearing and returns the items to open?',
  '["FPE1", "FP07", "FP05", "FPY1"]', 1,
  'FP07 resets clearing. FP06 clears items manually.');
select public.seed_q('sap-fscd-collections-disbursements', 5, 3,
  'With a oldest-first partial-clearing variant, a 9,000 payment meets three 4,000 items. What remains open?',
  '["3,000 of the third item", "All items", "Nothing", "9,000 on the first item"]', 0,
  'Items 1 and 2 are fully cleared (8,000), and the remaining 1,000 partly clears item 3, which leaves 3,000 open.');
select public.seed_q('sap-fscd-collections-disbursements', 5, 4,
  'A customer is owed a 2,000 refund and owes a 12,000 premium on the same contract account. What can happen?',
  '["Nothing, they must be handled separately", "The credit and debit can offset each other, leaving 10,000 to be paid", "The premium is cancelled", "The refund is doubled"]', 1,
  'Credits and debits on one account can clear each other, which reduces cash movements both ways.');

-- ---------------------------------------------------------------------
-- Lesson 6
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 6, 'Module 5 · Disbursements', 'Outgoing payments: the payment program and disbursements',
  'Paying claims, refunds and commissions: payment methods, the payment run, payment media, locks, cheques and approvals.',
$md$## What are disbursements?

A **disbursement** is money the insurer pays out. In FS-CD each is first posted as a **payable** (a credit on a contract account, owed to a business partner). The **payment program** then turns the payable into a real payment.

Typical disbursements:

| Type | Source | Example |
|---|---|---|
| **Claim payment** | Claims system | 80,000 to a garage |
| **Refund** | Premium cancelled or overpaid | 2,000 back to a customer |
| **Commission** | Commission system | 1,500 to a broker |
| **Recovery sharing, expenses** | Various | Salvage or reimbursement items |

The claims, commission and other systems can send **collection and disbursement orders** to FS-CD, so payables appear without manual entry.

## The payment run

The payment program (the **payment run** or debit memo run) is started with transaction `FPY1`. It selects due items, applies the rules, creates payments and produces the **payment media**.

A payment run does these jobs for **both** directions:

| Direction | Example | Result |
|---|---|---|
| **Outgoing payments** | Claim, refund, commission | Bank transfer, cheque or card refund is created |
| **Incoming payments initiated by the company** | Direct debit | Debit file is sent to the bank |
| **Internal clearing / transfer posting** | Offset credit against debit | Cleared without cash moving |
| **Payment cards** | Card collection | Payment card order is created |

### What the run needs

1. **Open items due** on the run date (due date, deferral date and locks decide).
2. A **payment method** that fits: it is found from the item, the contract account, the business partner or the alternative payer/payee, and it must be allowed in the country and for the amount.
3. **Bank details** of the payee (or payer).
4. A **house bank** configured to pay from.
5. No **payment lock** or **clearing restriction**.

### Run control and grouping

The payment run looks at a combination of **business partner, contract account and contract**. Items are **grouped** so one payment can cover several items for the same payee. Typical grouping criteria: the payee, the currency, the payment method and the bank details. This is why a payee with ten refunds receives **one** transfer, not ten.

Useful data that changes the outcome:

| Data | Effect |
|---|---|
| **Alternative payee** | The claim is paid to the garage, not the policyholder |
| **Alternative payer** | A company pays the employee's premium |
| **Bank ID** or **credit card ID** of the partner | Which account is paid |
| **Payment method** | Transfer, cheque, direct debit, card |
| **Due date and deferral date** | When the item becomes eligible |
| **Payment lock** | Blocks payment (for example while a claim is disputed) |
| **Clearing restriction** | Prevents clearing until the restriction ends |

## After the run

1. The **payment media** (bank files or cheques) are created and sent to the bank.
2. FS-CD posts the payment and **clears** the payable against the **bank clearing account**.
3. After **reconciliation key transfer**, the GL receives the totals.
4. The bank confirms. Payments the bank **cannot execute** (closed account, wrong number) come back in a **returns lot** (lesson 8).

## Cheques and unclaimed money

FS-CD handles **cheque** payments, including voiding and re-issuing, and supports the **escheatment** process for cheques that the payee has not cashed after a defined time: the money may need to be reported or transferred to the authorities under local law. This is a good topic to confirm with your local compliance team.

## Controls: protecting money going out

Sending money out is the highest-risk step. Typical controls:

- **Four-eyes principle**: a second person approves large payments, through a **payment release** workflow where configured.
- **Payment locks** for disputed or unchecked items.
- **Duplicate checks** and validation of bank details.
- **Reports and logs** of every payment run.
- **Separation of duties**: the person who maintains bank details should not release payments.

> ⚠️ **Wrong bank details are the most expensive master data error.** Money paid to the wrong account is hard to recover, so validate changes and keep change logs.

## Cross-country payments

FS-CD supports **BIC and IBAN** codes in cross-country payments for payment lots and transfers. Configure and test currencies, bank charges and payment formats by country.

## A worked example

Three payables are due:

| Payee | Item | Amount |
|---|---|---|
| Garage | Claim C-77 | 60,000 |
| Garage | Claim C-81 | 20,000 |
| Arjun | Refund | 2,000 |

The payment run groups the two garage items into **one** payment of 80,000 by bank transfer and creates a separate payment of 2,000 to Arjun. If Arjun also owes a 10,000 premium on the same account and offsetting is enabled, the run instead **clears the refund against the premium** and no 2,000 transfer is made.

## Try it

Describe, step by step, what happens to a 5,000 claim payable from posting to bank, naming the payment method, the run, the media, the clearing and the GL transfer. Then list three reasons it might **not** be paid in the run, and where you would look for each.

## Key takeaways

- Disbursements are first posted as payables, then paid by the payment run (`FPY1`).
- Items are selected by due date and locks, grouped per payee, and paid by a fitting payment method.
- Alternative payee, payment locks and release workflows control who gets paid and when.
- Payments that the bank cannot process return as returns (lesson 8).$md$,
  35
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 6, 1,
  'Which transaction starts the payment run (payment and debit memo run) in FI-CA and FS-CD?',
  '["FP05", "CAA1", "FPY1", "FP09"]', 2,
  'FPY1 is the payment run. FP05 handles payment lots and FP09 returns lots.');
select public.seed_q('sap-fscd-collections-disbursements', 6, 2,
  'A claim payable has a payment lock. What happens in the payment run?',
  '["It is paid anyway", "It is deleted", "It is written off", "It is not paid until the lock is removed"]', 3,
  'A payment lock blocks payment, for example while a claim is disputed.');
select public.seed_q('sap-fscd-collections-disbursements', 6, 3,
  'Why would the payment run send one payment for several items to the same garage?',
  '["It cannot send more than one", "A bug", "Items are grouped per payee, currency and payment method", "The bank requires it"]', 2,
  'Grouping reduces the number of payments and bank charges for items to the same payee.');
select public.seed_q('sap-fscd-collections-disbursements', 6, 4,
  'What is an alternative payee used for?',
  '["To pay the money to a different party than the account holder, for example a repair garage", "To hide the business partner", "To change the currency", "To lock the account"]', 0,
  'It lets payments of a claim go to the party that should receive it.');

-- ---------------------------------------------------------------------
-- Lesson 7
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 7, 'Module 6 · Overdue items', 'Dunning, collection strategies and write-offs',
  'How overdue items are chased: dunning procedures and levels, collection strategies, locks, collection agencies and write-offs.',
$md$## Why chasing matters

Late premiums mean **lost cash**, **covered customers who are not paying** and, if ignored too long, a mess of lapsed policies. **Dunning** is the structured process of reminding customers about overdue items and escalating if they do not pay.

## Two ways to dun in FS-CD

FS-CD offers two approaches:

| | **Dunning by dunning procedure** | **Dunning by collection strategy** |
|---|---|---|
| **Idea** | Fixed **dunning levels** with days and actions | A **flexible strategy** of **steps** controlled by rules, including the Business Rule Framework |
| **Strength** | Simple, well known, easy to explain | Rules can adapt to the situation, and follow-up steps can be reversed more flexibly |
| **Setup** | Dunning procedure assigned to the contract account or item | A collection strategy assigned to the account or item |

Which one a project uses depends on its configuration and on the business function activated for it.

## How a dunning procedure works

A dunning procedure defines:

- **Levels** (1, 2, 3 and so on) with a **number of days overdue** that triggers each level.
- **Minimum amounts**: items below a threshold are not dunned.
- **Charges** and **interest** to add.
- **Letters**: which text to print at each level.
- **Actions** at higher levels: lock the account, escalate, send to a collection agency.

Example procedure for private customers:

| Level | Trigger | Action |
|---|---|---|
| **1** | 10 days overdue | Friendly reminder letter |
| **2** | 20 days overdue | Firm reminder with a charge |
| **3** | 35 days overdue | Final notice, **lock the policy for billing/collection changes**, flag for the collection agency |

The procedure is assigned to the **contract account** (transaction `CAA2`) or can be assigned for **individual line items**, so one overdue item can follow a different path from the rest.

## The two runs

Dunning is done in two steps so a person can check before letters go out:

1. **Dunning proposal run**: the system finds overdue items, decides the dunning level for each account and creates a **proposal**. Nothing is sent yet.
2. **Dunning activity run**: after review, the system **executes** the proposal: creates dunning notices, updates the dunning level on the items, and runs the actions (locks, collection agency hand-over).

Dunning notices use forms made with the **Print Workbench** (transaction `EFRM`). The implementation settings are reached from the FI-CA implementation guide (`FICAIMG`) under the dunning menu.

## Locks: stop dunning when it is wrong

Never chase a customer who has just paid or who disputes the amount. Use:

| Lock | Effect |
|---|---|
| **Dunning lock** | The item or account is skipped in dunning runs |
| **Payment lock** | The item will not be paid or debited |
| **Clearing lock** | The item will not be cleared automatically |

When receivables reach a specific dunning level, the dunning activity run can also **lock the contract account or service** for the business partner automatically, for example stopping a policy change.

## Collection agencies and write-offs

When internal chasing fails:

1. **Submit receivables to a collection agency**. FS-CD supports handing over items and tracking the result.
2. **Write off** what is not collectible. The write-off clears the receivable, and the GL records an expense or an adjustment of an allowance. Write-off needs authorisation, documentation and tax review.
3. **Instalments and payment plans** can rescue a case before write-off: a customer who cannot pay 12,000 at once may agree to six payments of 2,000.

## Worked example

| Day | Event |
|---|---|
| 1 Jan | Premium of 12,000 due, not paid |
| 11 Jan | Dunning proposal run finds the item 10 days overdue, proposes level 1 |
| 12 Jan | Activity run sends the reminder |
| 15 Jan | Customer pays. Payment clears the item, so it is **no longer overdue** and drops out of dunning |
| 21 Jan | Had they not paid, level 2 would have been proposed |

If a payment arrives on 12 Jan *after* the proposal was created but before the activity run, the system should not send the letter. Test this timing scenario.

## Common mistakes

- No dunning procedure on newly created contract accounts, so overdue items are never chased.
- Dunning runs set too frequently, so customers receive letters a day after paying.
- Forgetting to remove the dunning lock afterwards, which freezes collections for months.
- Writing off without checking whether a payment is sitting in the clarification account.

## Try it

Design a three-level dunning procedure for corporate customers (longer deadlines, no automatic lock). Write the days, charges and actions, then list five test cases (including one where the customer pays between proposal and activity).

## Key takeaways

- Dunning chases overdue items by levels or by collection strategy.
- Run it as a proposal first, then an activity run.
- Use locks to stop dunning when it would be wrong. Hand to collection agencies or write off at the end.
- Assign the dunning procedure on the contract account (`CAA2`) or on items. Forms use the Print Workbench (`EFRM`).$md$,
  35
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 7, 1,
  'What is the purpose of the dunning proposal run?',
  '["To send letters immediately", "To delete overdue items", "To pay claims", "To find overdue items and propose dunning levels for review before anything is sent"]', 3,
  'The proposal is a checkable preview. The activity run executes it.');
select public.seed_q('sap-fscd-collections-disbursements', 7, 2,
  'Which transaction changes a contract account, for example to assign a dunning procedure?',
  '["FPY1", "FP09", "FPL9", "CAA2"]', 3,
  'CAA2 changes a contract account, which is where the dunning procedure is normally assigned.');
select public.seed_q('sap-fscd-collections-disbursements', 7, 3,
  'A customer disputes an item. What should you use to stop it being chased while you investigate?',
  '["A dunning lock", "Write it off immediately", "Delete the business partner", "Reverse the company code"]', 0,
  'A dunning lock skips the item in dunning runs until the lock is removed.');
select public.seed_q('sap-fscd-collections-disbursements', 7, 4,
  'Which statement is true about dunning by collection strategy?',
  '["It is the same as printing a letter", "It does not exist in FS-CD", "It is a flexible rule-driven approach to follow-up steps", "It deletes open items"]', 2,
  'Collection strategies give rule-driven, flexible follow-up compared to the fixed level approach of a dunning procedure.');

-- ---------------------------------------------------------------------
-- Lesson 8
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 8, 'Module 7 · End to end', 'Returns, reconciliation, an end-to-end scenario and interview readiness',
  'What happens when payments bounce, how to reconcile with the general ledger, a full premium-to-write-off scenario and the questions to expect.',
$md$## Returns: when a payment fails

A payment can fail **after** the system thought it was done:

| Direction | Example of a failure |
|---|---|
| **Direct debit (incoming)** | Customer has insufficient funds, account closed, debit disputed |
| **Cheque (incoming)** | Cheque bounces |
| **Transfer (outgoing)** | Bank cannot credit the payee: invalid account or closed account |

The bank reports these as **returns**. FS-CD processes them in a **returns lot**, similar to a payment lot:

1. **Create** the returns lot, manually (transaction `FP09`) or by a program from a bank statement upload (the bank data memory can be used to transfer returns).
2. **Change** the lot: items can be added, deleted and corrected.
3. **Close** and **post** the lot.

When a returns lot posts, the system:

- **Reverses the clearing**: the original items are **open again** (for a failed incoming payment) or the **payable returns** (for a failed outgoing payment).
- Uses the **bank clearing account** for the return type, bank return or cheque return, unless you enter a specific one.
- Can create **return charges** (fees) and **locks** such as a payment lock for that bank detail so the same failure does not repeat.
- Starts the dunning process again, since the item is overdue again.

Returns are common, so **design the process**: who contacts the customer, how bank details get corrected, and when the item is chased again.

## Month-end and general ledger reconciliation

At the period end:

1. **Close** the reconciliation keys.
2. **Transfer** them to the general ledger.
3. **Reconcile**: compare the receivable and payable balances in the GL reconciliation accounts with the open items in FS-CD. They should agree.
4. Review the **clarification** and **interim** accounts. They should be small and aged under policy.
5. Review **open lots** and **unposted documents**.
6. Run **reports** for aged receivables, write-offs and bank clearing reconciliation.

Balances can be checked per business partner or contract account using `FPL9`, and the **Business Partner Financial Overview** app provides a 360-degree view.

## A complete scenario: premium, failed debit and write-off

Follow Priya's annual health premium:

| Step | Event | FS-CD effect |
|---|---|---|
| 1 | Policy system sends a premium of 12,000 | Document posted: BP item on contract account 4000001234, GL items for income and tax |
| 2 | Direct debit selected by the payment run on the due date | Payment medium sent to the bank. Item is cleared against bank clearing |
| 3 | Bank returns the debit: insufficient funds | Returns lot posted. Clearing reversed. The item is **open again** |
| 4 | Dunning proposal after 10 days | Level 1 reminder |
| 5 | Customer promises to pay and a **dunning lock** is set for 7 days | No letters |
| 6 | Lock expires, no payment. Level 2 after 20 days | Reminder with charge |
| 7 | Level 3 after 35 days | Account locked for changes and item sent to the collection agency |
| 8 | Agency collects 5,000 and the customer defaults on the rest | Partial payment clears 5,000 |
| 9 | After review the remaining 7,000 is **written off** | Receivable cleared, expense posted, and policy cancelled by the policy system |
| 10 | Month-end | Reconciliation key transfer and balance reconciliation |

This single scenario touches posting, payment run, returns, dunning, locks, collection agencies, write-off and reconciliation. It is a good **regression test** and a perfect interview story.

## Testing checklist for an FS-CD project

- Master data: partners, contract accounts, relationships, bank data and dunning procedures created and validated.
- Postings: premium, refund, claim, commission, reversal, transfer posting.
- Incoming payments: matching, partial, overpayment, unassigned, wrong reference.
- Clearing variants: oldest-first, whole-items-only, offsetting credits and debits.
- Payment run: grouping, alternative payee, locks, deferral.
- Returns: bank and cheque returns and the re-dunning behaviour.
- Dunning: level progression, locks, proposal-to-activity timing.
- Reconciliation: GL transfer and balance agreement.
- Authorisations and separation of duties.
- Performance: mass runs with realistic volumes, in parallel.

## Interview-ready questions

1. What is the difference between FI-AR and FS-CD? *(volume, business partner and contract account structure, payables and receivables together, insurance-specific features)*
2. What does a contract account contain, and why can a partner have many? *(payment, dunning, clearing and correspondence rules per account)*
3. What happens when a payment cannot be assigned? *(on account or interim account, then clarification)*
4. How does clearing decide which items a payment settles? *(clearing type + category → variant)*
5. How do you correct a posting made to the wrong account? *(transfer posting, not deletion)*
6. What is the role of the reconciliation key? *(summarised transfer to GL and reconciliation)*
7. Walk me through a returned direct debit. *(returns lot, clearing reset, dunning restart)*
8. How would you stop dunning for a disputed item? *(dunning lock, with an owner and an end date)*

## Where to go next

- Revisit the **SAP S/4HANA Basics** course for the surrounding landscape (Business Partner, Universal Journal, Fiori).
- If you want to extend FS-CD with custom reports or interfaces, take the **SAP ABAP** course.
- Practise in a sandbox with the scenario above, and write your own **test cases** and expected results.

## Try it

Turn the scenario table above into a **test script**: for each step, write the transaction or app, the input data, the expected result, and who checks it. Add two negative tests, for example posting a document to a locked account, and paying a lot that is not closed.

## Key takeaways

- Returns reopen the items and restart collection. Process them in a returns lot (`FP09`).
- Reconcile FS-CD open items against GL balances every period, and watch clarification accounts.
- The end-to-end scenario links every lesson: posting, payment, clearing, dunning, write-off and reconciliation.
- Good consultants prove their design with structured test cases.$md$,
  40
from public.courses c where c.slug = 'sap-fscd-collections-disbursements'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-fscd-collections-disbursements', 8, 1,
  'What does posting a returns lot for a failed direct debit normally do?',
  '["Reverses the clearing so the item is open again, and the item can be chased again", "Deletes the customer", "Writes the item off", "Creates a new policy"]', 0,
  'A returned debit means the money never arrived. The original item becomes open again and collection resumes.');
select public.seed_q('sap-fscd-collections-disbursements', 8, 2,
  'At month end, what should be reconciled?',
  '["Only the printer queue", "The company logo", "Browser cookies", "The GL receivable and payable balances against the open items in FS-CD"]', 3,
  'The GL holds summaries and FS-CD the detail. The two should agree after the reconciliation key transfer.');
select public.seed_q('sap-fscd-collections-disbursements', 8, 3,
  'Which transaction processes returns lots?',
  '["FP09", "FP05", "FPY1", "CAA1"]', 0,
  'FP09 handles returns lots. FP05 handles payment lots.');
select public.seed_q('sap-fscd-collections-disbursements', 8, 4,
  'In the full scenario, what happens after the collection agency recovers 5,000 of a 12,000 item and the rest is considered uncollectible?',
  '["Nothing is ever done", "The customer receives 12,000", "The 5,000 payment is cleared and the remaining 7,000 is written off after review", "The reconciliation key is deleted"]', 2,
  'The recovered money clears part of the item, and the uncollectible remainder is written off with authorisation.');
