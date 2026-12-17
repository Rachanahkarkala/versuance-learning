-- =====================================================================
-- Course: SAP ABAP, from first program to modern ABAP Cloud (8 lessons, 32 quiz questions)
-- Run AFTER schema.sql. Safe to re-run: existing rows are left untouched.
-- =====================================================================

insert into public.courses
  (slug, title, subtitle, description, level, duration_label, emoji, accent, outcomes, faqs, is_published, sort_order)
values (
  'sap-abap',
  'SAP ABAP: From First Program to Modern ABAP Cloud',
  'Write real ABAP: data types, internal tables, ABAP SQL, classes, reports and ALV, then CDS views and the RESTful programming model, with debugging, testing and clean-core habits.',
  $t$A hands-on developer course that takes you from "what is ABAP?" to building modern, upgrade-safe code. You will learn the language the way professionals use it today: inline declarations, constructor expressions, ABAP SQL, object-oriented design, exception handling, unit tests, CDS views and the ABAP RESTful Application Programming Model (RAP). Classic techniques that still run most existing systems (reports, selection screens, ALV, function modules, user exits and BAdIs) are covered too, so you can work on real projects from day one. Every lesson has complete code you can type into a sandbox system, a practical exercise and a quiz.$t$,
  'Beginner to Intermediate',
  'About 4 weeks',
  '⌨️',
  'mint',
  array[
    'Explain the SAP three-tier architecture, work processes, packages and transports',
    'Write ABAP with modern syntax: inline declarations, string templates and constructor expressions',
    'Work confidently with structures and internal tables (standard, sorted, hashed)',
    'Create dictionary objects and write efficient ABAP SQL, including joins, aggregates and updates',
    'Design classes and interfaces, handle exceptions and write ABAP Unit tests',
    'Build reports with selection screens, authority checks and ALV output',
    'Read and write CDS view entities and describe the RAP stack from behaviour definition to OData service',
    'Debug, trace and tune programs, and choose the right extension technique for clean core'
  ],
  $j$[
    {"q": "Do I need programming experience?", "a": "Basic logic helps (variables, if/else, loops) but lesson 2 teaches them from scratch. If you have programmed in any language, you will move faster."},
    {"q": "Where do I practise?", "a": "You need an ABAP system: a training or sandbox system from your team, or an SAP-provided developer trial. Use ABAP development tools (Eclipse, or the VS Code version) for modern work. Never experiment in a live company system."},
    {"q": "Is classic ABAP still worth learning?", "a": "Yes. A huge amount of existing code and many support jobs are classic ABAP. The course teaches the language once and shows both styles, and it points out what is allowed in the clean ABAP Cloud model."},
    {"q": "I get a syntax error I do not understand.", "a": "Copy the exact message, check the line it points to, and ask the AI tutor. Most beginner errors are a missing period, a wrong type, or a field name typo."}
  ]$j$::jsonb,
  true,
  -20
)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------
-- Lesson 1
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 1, 'Module 1 · Getting started', 'The ABAP landscape, tools and your first program',
  'What ABAP is, how an SAP system is structured, the tools you will use and how to run a first program.',
$md$## What is ABAP?

**ABAP** (Advanced Business Application Programming) is the programming language SAP applications are written in. Standard SAP code, your company's custom reports, interfaces and extensions, and new cloud apps all use it. ABAP code lives **inside the SAP system's database** and runs on the **application server**.

Why people still learn it: SAP systems run the finances, supply chains and payrolls of a huge part of the business world, and every project needs people who can extend and fix them.

## The three-tier architecture

| Tier | What it does | Example |
|---|---|---|
| **Presentation** | What the user sees | Fiori launchpad in a browser, SAP GUI, ABAP development tools |
| **Application server** | Runs ABAP programs in **work processes** | The ABAP runtime |
| **Database** | Stores data, and in S/4HANA also runs heavy logic | SAP HANA |

The application server has several types of **work processes**: *dialog* (interactive users), *background* (scheduled jobs), *update* (database updates), *spool* (printing) and *enqueue* (locks). When a program runs for a long time in dialog mode, it can time out. Heavy jobs belong in the background.

## Clients, packages and transports

- A **client** is a separate business data environment inside one system. Some customising and data is **client-specific**, and development objects are usually **cross-client**.
- Every development object belongs to a **package** (for example `ZSALES`). Packages group objects and define who may use them.
- A **transport request** carries your changes from the development system to test and then production. You do not copy code by hand between systems: you release the transport and it is imported by the administrator.
- **Naming rule:** customer objects start with `Z` or `Y` (or a registered namespace) so they never clash with SAP's own names.

## Your tools

| Tool | What it is |
|---|---|
| **ABAP Development Tools (ADT)** | The modern IDE. It runs in **Eclipse**, and SAP has also released ADT for **Visual Studio Code**. Required for CDS and RAP. |
| **SE80 Object Navigator** | Classic all-in-one browser for packages, programs, classes |
| **SE38 / SE24 / SE37** | Classic editors for programs, classes and function modules |
| **SE11** | ABAP Dictionary: tables, data elements, structures |
| **SE09 / SE10** | Transport organiser |
| **ST22** | Short dumps (runtime errors) |
| **SM37** | Background job overview |

## Classic ABAP versus ABAP Cloud

| | **Classic ABAP** | **ABAP Cloud** |
|---|---|---|
| **Where** | On-premise and private cloud | Public cloud, BTP ABAP environment, and on-stack in S/4HANA |
| **Tools** | SAP GUI and ADT | ADT only |
| **UI** | Reports, dynpros, ALV | SAP Fiori (generated via RAP) |
| **Allowed objects** | Almost everything | **Released** objects and APIs only |
| **Direct table access** | Allowed | Through CDS views and released APIs |

ABAP Cloud is the model for **clean core** development. Many learners start with classic ABAP because most existing code uses it, then move to ABAP Cloud for new work. This course teaches the shared language first.

## Your first program

Create a class in a package (`File > New > ABAP Class` in ADT) named `ZCL_HELLO`:

```abap
CLASS zcl_hello DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_hello IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(name) = `Versuance`.
    out->write( |Hello, { name }!| ).
  ENDMETHOD.
ENDCLASS.
```

Activate it (`Ctrl+F3`) and run it as an ABAP application (console) with `F9`. The output appears in the Console view. This console-class pattern works in both classic and cloud systems.

In a classic system you can also write a **report**:

```abap
REPORT zhello.
START-OF-SELECTION.
  DATA(name) = `Versuance`.
  WRITE: / |Hello, { name }!|.
```

> ⚠️ **Three rules from day one.** Every statement ends with a **period**. Names are not case sensitive, but be consistent. Save is not enough: you must **activate** an object before it can run.

## Try it

1. Create a package (or use the one your trainer gives you) and a transport request.
2. Create `ZCL_HELLO`, run it, then change the greeting to include today's date using `sy-datum` (classic) or `cl_abap_context_info=>get_system_date( )` (cloud).
3. Deliberately remove a period, activate, and read the syntax error message. Fix it.

## Key takeaways

- ABAP runs on the application server and is stored in the database.
- Objects live in packages and travel by transport request.
- ADT is the modern tool. SE80, SE11 and friends are classic tools you will still meet.
- ABAP Cloud allows only released objects and is the clean-core model.$md$,
  25
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 1, 1,
  'Which statement about transport requests is correct?',
  '["They carry changes from development to test and production in a controlled way", "They are used to copy code by hand between systems", "They are only for printing", "They delete old code"]', 0,
  'Transports move changes safely between systems, so nobody copies code manually.');
select public.seed_q('sap-abap', 1, 2,
  'A custom program should be named:',
  '["Starting with SAP_", "Any name, it makes no difference", "Starting with a number", "Starting with Z or Y or a registered namespace"]', 3,
  'Customer objects use Z or Y (or a namespace) so they never clash with SAP delivered names.');
select public.seed_q('sap-abap', 1, 3,
  'What must you do after saving a new ABAP class before it can run?',
  '["Nothing, saving is enough", "Restart the database", "Print it", "Activate it"]', 3,
  'Only active objects can run. Syntax is checked at activation.');
select public.seed_q('sap-abap', 1, 4,
  'Which is true about ABAP Cloud?',
  '["It allows only released objects and APIs and is the clean-core development model", "It lets you use any internal SAP table directly", "It requires SAP GUI only", "It cannot be used with S/4HANA"]', 0,
  'ABAP Cloud restricts development to released, upgrade-stable interfaces, which keeps the core clean.');

-- ---------------------------------------------------------------------
-- Lesson 2
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 2, 'Module 1 · Getting started', 'Language basics: types, variables and control flow',
  'Data types, inline declarations, string templates, operators, IF, CASE, loops and constructor expressions.',
$md$## Declaring data

Everything in ABAP is **typed**. You declare a variable with `DATA` and a type.

```abap
DATA lv_count   TYPE i.                        " whole number
DATA lv_price   TYPE p LENGTH 8 DECIMALS 2.     " packed number: use for money
DATA lv_name    TYPE string.                    " text of any length
DATA lv_flag    TYPE abap_bool.                 " true/false
CONSTANTS c_limit TYPE i VALUE 100.
```

**Inline declaration** creates the variable where it is first used, and the type is taken from the value:

```abap
DATA(lv_total) = 10 * 5.            " type i
DATA(lv_text)  = `ABAP rocks`.      " type string
```

## The built-in types you will use most

| Type | Meaning | Use for |
|---|---|---|
| `i` | 4-byte integer | Counters, quantities |
| `p` | Packed decimal (exact) | **Money and anything needing exact decimals** |
| `decfloat16`, `decfloat34` | Decimal floating point | Precise calculations without surprises |
| `f` | Binary floating point | Scientific values (rounding errors possible) |
| `c` | Fixed-length text | Short codes, legacy fields |
| `string` | Variable-length text | General text |
| `n` | Numeric text (digits only) | Numbers with leading zeros, like postal codes |
| `d`, `t` | Date, time | `20261217`, `143000` |
| `x`, `xstring` | Raw bytes | Files, hashes |

> ⚠️ **Never use `f` for money.** Binary floating point cannot store 0.1 exactly. Use `p` or `decfloat34`.

## String templates and operators

```abap
DATA(lv_msg) = |Order { lv_id } totals { lv_price CURRENCY = 'INR' } rupees.|.
DATA(lv_all) = lv_name && ` - ` && lv_text.    " && joins text
```

- Arithmetic: `+ - * / ** DIV MOD`
- Comparison: `=  <>  <  >  <=  >=` and `IS INITIAL`, `IS NOT INITIAL`, `BETWEEN`, `CP` (pattern), `CS` (contains string)
- **Initial** means "empty value for the type": zero, space, blank date.

## Control flow

```abap
IF lv_count > c_limit.
  out->write( 'Too many' ).
ELSEIF lv_count = 0.
  out->write( 'None' ).
ELSE.
  out->write( 'OK' ).
ENDIF.

CASE lv_flag.
  WHEN abap_true.  out->write( 'Yes' ).
  WHEN abap_false. out->write( 'No' ).
ENDCASE.

DO 5 TIMES.
  out->write( |Round { sy-index }| ).
ENDDO.

DATA(lv_i) = 1.
WHILE lv_i <= 3.
  lv_i = lv_i + 1.
ENDWHILE.
```

`sy-index` counts loop passes, and `sy-subrc` is the **return code** most statements set (0 means success). Checking it is a core ABAP habit.

## Constructor expressions

Compact expressions that return a value:

```abap
DATA(lv_grade) = COND string( WHEN lv_score >= 80 THEN `A`
                              WHEN lv_score >= 60 THEN `B`
                              ELSE `C` ).

DATA(lv_label) = SWITCH string( lv_status
                                WHEN 'N' THEN `New`
                                WHEN 'C' THEN `Closed`
                                ELSE `Unknown` ).
```

## A complete example

```abap
METHOD if_oo_adt_classrun~main.
  DATA lv_price TYPE p LENGTH 8 DECIMALS 2 VALUE '499.50'.
  DATA(lv_qty)   = 3.
  DATA(lv_net)   = lv_price * lv_qty.
  DATA(lv_gst)   = lv_net * '0.18'.
  out->write( |Net: { lv_net }  GST: { lv_gst }  Total: { lv_net + lv_gst }| ).
ENDMETHOD.
```

Expected output: `Net: 1498.50  GST: 269.73  Total: 1768.23`.

## Common mistakes

- Using `/` with integers and expecting decimals. Declare a `p` or `decfloat34` target.
- Comparing text with a different case or trailing spaces, and wondering why it does not match.
- Forgetting the colon `:` rule: a colon chains statements, like `DATA: a TYPE i, b TYPE i.`.

## Try it

Write a method that, for a given `lv_qty` and unit price, applies a 5% discount when the quantity is 10 or more, then prints the final amount with 2 decimals. Use `COND` for the discount.

## Key takeaways

- Use `p` or `decfloat34` for money, never `f`.
- Inline declarations (`DATA(x) = ...`) and string templates make code shorter and clearer.
- `sy-subrc = 0` means success. Always check it after statements that set it.
- `COND` and `SWITCH` return values from conditions.$md$,
  30
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 2, 1,
  'Which data type should you use for exact money amounts?',
  '["f (binary floating point)", "p (packed decimal) or decfloat34", "c (character)", "x (hexadecimal)"]', 1,
  'Packed and decimal floating types store decimals exactly. Binary floating point can introduce rounding errors.');
select public.seed_q('sap-abap', 2, 2,
  'What does DATA(lv_total) = 10 * 5. do?',
  '["Declares lv_total inline and gives it the type of the value, here an integer", "Syntax error", "Declares a string", "Deletes lv_total"]', 0,
  'Inline declaration creates the variable at its first use and infers the type from the expression.');
select public.seed_q('sap-abap', 2, 3,
  'What does sy-subrc = 0 usually mean after a statement like READ TABLE or SELECT?',
  '["The statement failed", "The system crashed", "Nothing, it is random", "The statement succeeded or found something"]', 3,
  'A return code of 0 means success. Non-zero values mean not found or another kind of failure.');
select public.seed_q('sap-abap', 2, 4,
  'Which expression returns a value based on conditions?',
  '["DO", "ENDIF", "COND", "WRITE"]', 2,
  'COND (and SWITCH) are constructor expressions that evaluate to a value.');

-- ---------------------------------------------------------------------
-- Lesson 3
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 3, 'Module 2 · Data in memory and in the database', 'Structures and internal tables',
  'Structured types, the three table kinds, reading and looping, constructor expressions for tables and performance tips.',
$md$## Structures

A **structure** groups fields of different types into one unit, like a single row.

```abap
TYPES: BEGIN OF ty_employee,
         id     TYPE i,
         name   TYPE string,
         dept   TYPE string,
         salary TYPE p LENGTH 8 DECIMALS 2,
       END OF ty_employee.

DATA(ls_emp) = VALUE ty_employee( id = 1 name = `Asha` dept = `FI` salary = 55000 ).
out->write( ls_emp-name ).          " component access with a dash
```

## Internal tables: lists in memory

An **internal table** is a list of rows held in memory while your program runs. It is the most important data structure in ABAP.

```abap
DATA employees TYPE STANDARD TABLE OF ty_employee WITH EMPTY KEY.

employees = VALUE #(
  ( id = 1 name = `Asha`  dept = `FI` salary = 55000 )
  ( id = 2 name = `Ravi`  dept = `MM` salary = 48000 )
  ( id = 3 name = `Meera` dept = `FI` salary = 62000 ) ).
```

### The three table kinds

| Kind | Order | Access by | Best for |
|---|---|---|---|
| **STANDARD** | Insertion order | Index (position), or key (slow, scans) | General lists, small tables |
| **SORTED** | Always sorted by key | Index or key (fast, binary search) | Lookups on a key, ordered data |
| **HASHED** | None | Unique key only (fastest) | Large lookup tables with a unique key |

```abap
DATA lookup TYPE HASHED TABLE OF ty_employee WITH UNIQUE KEY id.
```

## Reading rows

```abap
DATA(ls_one)  = employees[ id = 2 ].               " table expression, raises an exception if missing
DATA(ls_safe) = VALUE #( employees[ id = 9 ] OPTIONAL ).   " empty row instead of an exception

IF line_exists( employees[ dept = `MM` ] ).
  out->write( 'There is an MM employee' ).
ENDIF.

out->write( |Rows: { lines( employees ) }| ).
```

## Looping

```abap
LOOP AT employees ASSIGNING FIELD-SYMBOL(<emp>) WHERE dept = `FI`.
  <emp>-salary = <emp>-salary * '1.10'.    " changes the row in place
ENDLOOP.
```

- `ASSIGNING FIELD-SYMBOL(<emp>)` points at the row. It is fast and lets you change it directly.
- `INTO DATA(ls_emp)` works on a **copy**. Fine for reading, slower for wide rows.
- `REFERENCE INTO DATA(lr_emp)` gives a data reference. Use `lr_emp->name`.

## Changing and cleaning a table

```abap
APPEND VALUE #( id = 4 name = `Kiran` dept = `SD` salary = 51000 ) TO employees.
INSERT VALUE #( id = 5 name = `Neha` dept = `FI` salary = 58000 ) INTO TABLE employees.
DELETE employees WHERE id = 2.
SORT employees BY dept ASCENDING salary DESCENDING.
DELETE ADJACENT DUPLICATES FROM employees COMPARING dept.   " needs a sorted table
```

## Powerful table expressions

```abap
" Build a new table from an existing one
DATA(names) = VALUE string_table( FOR e IN employees ( e-name ) ).

" Total salary with REDUCE
DATA(total) = REDUCE decfloat34( INIT s = CONV decfloat34( 0 )
                                 FOR e IN employees
                                 NEXT s = s + e-salary ).

" Keep only the FI rows
DATA(fi_only) = FILTER #( employees WHERE dept = `FI` ).   " requires a sorted or hashed table with a suitable key
```

(`FILTER` needs a table with a **sorted or hashed key** on the filtered field, so declare one: `... WITH NON-UNIQUE SORTED KEY by_dept COMPONENTS dept`.)

## Performance habits

1. Use a **SORTED** or **HASHED** table for repeated lookups. Reading a standard table by key in a loop is slow on big data (it scans every row each time).
2. Prefer `ASSIGNING` or `REFERENCE INTO` over `INTO` for wide rows.
3. Do not `SORT` inside a loop. Sort once, before.
4. `READ TABLE ... BINARY SEARCH` on a standard table requires it to be sorted by that key first.

> ⚠️ **Classic code you will see.** Tables with **header lines** (`DATA itab TYPE TABLE OF mara WITH HEADER LINE`) and `OCCURS 0` are obsolete. Read them when you maintain old code, but do not write new ones. In ABAP Cloud they are not allowed.

## Try it

Using the `employees` table above: (1) print each department's headcount, (2) find the highest salary and the person's name, (3) create a second table of names whose salary is above the average. Use `REDUCE`, `FOR` and `LOOP AT` where they fit.

## Key takeaways

- A structure is one row. An internal table is a list of rows in memory.
- Choose standard, sorted or hashed by how you will search.
- Use field symbols or references to modify rows in place.
- `VALUE`, `FOR`, `REDUCE` and `FILTER` build tables compactly.$md$,
  35
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 3, 1,
  'Which internal table kind gives the fastest lookup by a unique key on a large table?',
  '["STANDARD", "SORTED", "None, they are all equal", "HASHED"]', 3,
  'Hashed tables use a hash algorithm on a unique key, so access time barely depends on size.');
select public.seed_q('sap-abap', 3, 2,
  'What is the effect of LOOP AT itab ASSIGNING FIELD-SYMBOL(<row>) and then changing <row>-salary?',
  '["Only a copy changes", "The row inside the table changes", "Nothing, it is read-only", "A database update happens"]', 1,
  'A field symbol points directly at the table row, so changes apply to the row in the table.');
select public.seed_q('sap-abap', 3, 3,
  'What does DATA(ls) = VALUE #( itab[ id = 9 ] OPTIONAL ). do if no row has id 9?',
  '["Raises a runtime exception", "Deletes the table", "Returns an empty row, with no exception", "Adds a row"]', 2,
  'OPTIONAL makes the table expression return an initial row instead of raising an exception when the row is missing.');
select public.seed_q('sap-abap', 3, 4,
  'Why should you avoid reading a big STANDARD table by key inside a loop?',
  '["It is not allowed", "It changes the data", "It uses no memory", "Each read scans rows one by one, so it gets very slow as data grows"]', 3,
  'Key access on a standard table is a linear scan. Use sorted or hashed tables for repeated lookups.');

-- ---------------------------------------------------------------------
-- Lesson 4
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 4, 'Module 2 · Data in memory and in the database', 'ABAP Dictionary and ABAP SQL',
  'Domains, data elements and tables, then SELECT, joins, aggregates, updates and the performance rules that matter.',
$md$## The ABAP Dictionary (DDIC)

The Dictionary defines the data model **once**, centrally, so every program uses the same definitions.

| Object | What it describes | Example |
|---|---|---|
| **Domain** | Technical properties: type and length, value range | `CHAR3` |
| **Data element** | Semantic meaning plus labels and help | `S_CARR_ID` ("Airline code") |
| **Structure** | A reusable group of fields, no data stored | `BAPIRET2` |
| **Transparent table** | A real database table | `SFLIGHT` |
| **Table type** | A reusable internal table definition | `STRING_TABLE` |
| **View / CDS view** | A defined read model over tables | `I_Customer` |

A table has **key fields** (a unique row identifier), and may have **foreign keys** linking to check tables. The classic tools are `SE11`, and in ADT you create tables and CDS views as source code.

## ABAP SQL basics

ABAP SQL is the database access language inside ABAP. The modern style uses **comma-separated fields**, **`@` before ABAP variables** and puts `INTO` at the end.

```abap
SELECT carrid, connid, fldate, price, currency
  FROM sflight
  WHERE carrid = 'LH'
    AND fldate >= '20260101'
  ORDER BY fldate
  INTO TABLE @DATA(flights).

IF sy-subrc <> 0.
  out->write( 'No flights found' ).
ENDIF.
```

- `INTO TABLE @DATA(flights)` declares the result table inline.
- `SELECT SINGLE ... INTO @DATA(ls_row)` reads one row.
- `UP TO 10 ROWS` limits the result.
- Always select **only the columns you need**.

## Joins

```abap
SELECT f~carrid, f~connid, f~fldate, c~carrname
  FROM sflight AS f
  INNER JOIN scarr AS c ON c~carrid = f~carrid
  WHERE f~fldate >= '20260101'
  INTO TABLE @DATA(rows).
```

An inner join returns only matching rows. A **LEFT OUTER JOIN** also keeps rows with no match (the right side fields are empty).

## Aggregates and grouping

```abap
SELECT carrid, COUNT(*) AS flights, AVG( price ) AS avg_price
  FROM sflight
  GROUP BY carrid
  ORDER BY flights DESCENDING
  INTO TABLE @DATA(stats).
```

Let the **database** do the counting, summing and averaging. This is code pushdown, and it beats looping in ABAP.

## Changing data

```abap
INSERT zemployee FROM @( VALUE #( id = 1 name = `Asha` ) ).
UPDATE zemployee SET dept = 'FI' WHERE id = 1.
DELETE FROM zemployee WHERE id = 2.
COMMIT WORK.
```

- Changes are made in a **database logical unit of work (LUW)**. `COMMIT WORK` makes them permanent and `ROLLBACK WORK` undoes uncommitted ones.
- `MODIFY` inserts or updates depending on whether the row exists.
- Never write to SAP standard tables directly. Use the proper business API or BAPI. Direct writes bypass checks and can corrupt data.

## The performance rules

| Rule | Why |
|---|---|
| **No SELECT inside a LOOP** | One database round trip per row. Use a join or one SELECT before the loop |
| Select only needed columns | Less data transferred and processed |
| Filter in the database with `WHERE` | Do not read everything and filter in ABAP |
| Use key or indexed fields in `WHERE` | Otherwise the database reads the whole table |
| Be careful with `FOR ALL ENTRIES` | See below |

### FOR ALL ENTRIES: the dangerous classic

```abap
IF ids IS NOT INITIAL.                         " ALWAYS check this
  SELECT * FROM sflight
    FOR ALL ENTRIES IN @ids
    WHERE carrid = @ids-carrid
    INTO TABLE @DATA(rows).
ENDIF.
```

Two traps: **if the driver table is empty, the WHERE is ignored and the whole table is read**, and **duplicate result rows are silently removed**. A join or a `WHERE ... IN` on a CDS view is usually safer on modern systems.

> ⚠️ **Open SQL versus Native SQL.** ABAP SQL (formerly Open SQL) works on every database and is checked by the system. Native SQL talks directly to the database and is not portable. Avoid it unless there is a documented reason.

## Try it

In a training system with the flight demo model: (1) list the 10 most expensive flights with the airline name using a join, (2) count flights per airline, (3) explain in one sentence why you should not write `SELECT * FROM sflight` inside a loop over airlines.

## Key takeaways

- Domain → data element → table: reusable, central definitions.
- Modern ABAP SQL: commas, `@variables`, `INTO` at the end.
- Let the database aggregate, join and filter.
- No SELECT in a loop, and guard every FOR ALL ENTRIES with an emptiness check.$md$,
  35
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 4, 1,
  'What is the best way to count flights per airline?',
  '["Select all rows and count in a LOOP", "Print each row and count by hand", "Use COUNT(*) with GROUP BY in the SELECT", "Use a header line"]', 2,
  'Aggregation belongs in the database. COUNT with GROUP BY returns just the result rows.');
select public.seed_q('sap-abap', 4, 2,
  'What happens with FOR ALL ENTRIES when the driver internal table is empty?',
  '["Nothing is read", "A syntax error is raised", "The WHERE condition is ignored and the whole table can be read", "The table is deleted"]', 2,
  'An empty driver table removes the restriction. Always check that it is not initial first.');
select public.seed_q('sap-abap', 4, 3,
  'Why is SELECT inside a LOOP a performance problem?',
  '["It is a syntax error", "It causes one database round trip per loop pass", "It deletes data", "It is not possible in ABAP"]', 1,
  'Many small database calls are far slower than one set-based call.');
select public.seed_q('sap-abap', 4, 4,
  'Which object describes the semantic meaning, labels and help of a field?',
  '["Data element", "Domain", "Table type", "Package"]', 0,
  'The data element carries meaning and texts. The domain carries the technical type and length.');

-- ---------------------------------------------------------------------
-- Lesson 5
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 5, 'Module 3 · Structuring code', 'Classes, interfaces and exception handling',
  'Object-oriented ABAP: classes, methods, visibility, inheritance, interfaces and class-based exceptions.',
$md$## Why objects?

Procedural code (long reports with sub-routines) gets hard to test and change. **Object-oriented (OO) ABAP** packages data and behaviour into **classes**, which you can test in isolation and reuse. Modern ABAP, including ABAP Cloud and RAP, is object-oriented.

## A class

```abap
CLASS lcl_account DEFINITION.
  PUBLIC SECTION.
    METHODS constructor IMPORTING iv_owner TYPE string.
    METHODS deposit     IMPORTING iv_amount TYPE decfloat34.
    METHODS withdraw    IMPORTING iv_amount TYPE decfloat34
                        RAISING   lcx_insufficient_funds.
    METHODS get_balance RETURNING VALUE(rv_balance) TYPE decfloat34.
  PRIVATE SECTION.
    DATA mv_owner   TYPE string.
    DATA mv_balance TYPE decfloat34.
ENDCLASS.

CLASS lcl_account IMPLEMENTATION.
  METHOD constructor.
    mv_owner = iv_owner.
  ENDMETHOD.

  METHOD deposit.
    mv_balance = mv_balance + iv_amount.
  ENDMETHOD.

  METHOD withdraw.
    IF iv_amount > mv_balance.
      RAISE EXCEPTION NEW lcx_insufficient_funds( ).
    ENDIF.
    mv_balance = mv_balance - iv_amount.
  ENDMETHOD.

  METHOD get_balance.
    rv_balance = mv_balance.
  ENDMETHOD.
ENDCLASS.
```

Parts to know:

- **DEFINITION** lists the public interface. **IMPLEMENTATION** holds the code.
- **Visibility:** `PUBLIC SECTION` (anyone), `PROTECTED SECTION` (the class and subclasses), `PRIVATE SECTION` (only this class). Keep data private and expose behaviour through methods. This is **encapsulation**.
- **Parameters:** `IMPORTING` (in), `EXPORTING` (out), `CHANGING` (in/out), `RETURNING` (a single result value, allowing functional use like `account->get_balance( )`).
- **Instance** members belong to an object (`DATA`, `METHODS`). **Static** members belong to the class (`CLASS-DATA`, `CLASS-METHODS`) and are called as `lcl_x=>method( )`.

> Order matters in a source file: define the exception class (`lcx_insufficient_funds`, shown below) **before** the class that raises it.

Create and use an object:

```abap
DATA(account) = NEW lcl_account( iv_owner = `Asha` ).
account->deposit( 500 ).
out->write( account->get_balance( ) ).
```

## Exceptions: handling errors properly

Exceptions are classes. Define your own by inheriting from an exception base class:

```abap
CLASS lcx_insufficient_funds DEFINITION INHERITING FROM cx_static_check.
ENDCLASS.
CLASS lcx_insufficient_funds IMPLEMENTATION.
ENDCLASS.
```

Handle them with `TRY ... CATCH`:

```abap
TRY.
    account->withdraw( 1000 ).
  CATCH lcx_insufficient_funds.
    out->write( 'Not enough money' ).
ENDTRY.
```

- `cx_static_check`: the compiler forces callers to handle or declare it (use for expected, recoverable situations).
- `cx_dynamic_check`: checked at runtime, like invalid arguments.
- `cx_no_check`: needs no declaration, for serious conditions.
- Add `CLEANUP` for code that must always run, and always catch the **most specific** exception.

## Inheritance and interfaces

```abap
CLASS lcl_savings DEFINITION INHERITING FROM lcl_account.
  PUBLIC SECTION.
    METHODS add_interest IMPORTING iv_rate TYPE decfloat34.
ENDCLASS.
```

- **Inheritance** ("is a"): the subclass gets the parent's public and protected members and can **redefine** methods.
- An **interface** is a contract of methods, with no code: `INTERFACE lif_payable. METHODS pay. ENDINTERFACE.` A class that `INTERFACES lif_payable` must implement them. Callers depend on the interface, so you can swap implementations (for example a real payment service and a test double).
- **Prefer composition and interfaces over deep inheritance.**

## Local versus global classes

A **local class** (`LCL_`) is defined inside a program or inside another class's include. A **global class** (`ZCL_`) is a repository object that any program can use, created in ADT or SE24. Use global classes for reusable logic. Interfaces are named `ZIF_`/`LIF_` and exceptions `ZCX_`/`LCX_`.

> ⚠️ **Avoid obsolete procedural habits.** `FORM`/`PERFORM` sub-routines and global variables work but make testing hard. Put logic in methods of a class instead, and keep the report as a thin layer that calls the class.

## Try it

Extend the account: add a `transfer( io_target, iv_amount )` method that withdraws from this account and deposits into another, and make sure it fails cleanly with the exception if there is not enough money. Then write a `TRY ... CATCH` around two transfers, one that works and one that fails.

## Key takeaways

- Keep data private and expose behaviour through public methods.
- Use class-based exceptions: `RAISE EXCEPTION NEW` and `TRY ... CATCH`.
- Interfaces describe what; classes implement how. Prefer interfaces over inheritance.
- Put logic in classes, not in reports.$md$,
  35
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 5, 1,
  'What is encapsulation?',
  '["Making all data public", "Keeping data private and exposing behaviour through methods", "Deleting classes", "Using only static methods"]', 1,
  'Encapsulation protects internal state so it can only be changed through controlled methods.');
select public.seed_q('sap-abap', 5, 2,
  'Which statement raises a class-based exception in modern ABAP?',
  '["RAISE EXCEPTION NEW lcx_my_error( ).", "MESSAGE E001.", "CALL EXCEPTION.", "STOP."]', 0,
  'RAISE EXCEPTION NEW creates and raises an exception object.');
select public.seed_q('sap-abap', 5, 3,
  'What is the difference between an interface and a class?',
  '["An interface only declares methods (a contract); a class implements behaviour", "They are identical", "An interface stores database data", "A class cannot have methods"]', 0,
  'An interface defines what must be offered. Classes that implement it supply the code.');
select public.seed_q('sap-abap', 5, 4,
  'Which visibility section should typically hold a class internal data?',
  '["PUBLIC SECTION", "PRIVATE SECTION", "No section", "GLOBAL SECTION"]', 1,
  'Private data stays hidden, which is the basis of encapsulation.');

-- ---------------------------------------------------------------------
-- Lesson 6
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 6, 'Module 3 · Structuring code', 'Reports, selection screens, authority checks and ALV',
  'The classic report that still powers many support tasks: selection screens, events, authorisations, ALV output and background jobs.',
$md$## Why learn reports?

In many companies the first tasks given to a new ABAP developer are reports: "list open items by customer", "check these postings", "fix the output of this list". Reports are **classic ABAP** (not available in ABAP Cloud, where the equivalent is a Fiori app) but they remain everywhere, so you need to read and write them.

## Anatomy of a report

```abap
REPORT zr_flights.

DATA gs_flight TYPE sflight.                     " used to define the select-option

PARAMETERS     p_carr TYPE s_carr_id DEFAULT 'LH' OBLIGATORY.
SELECT-OPTIONS s_date FOR gs_flight-fldate.      " from/to ranges

INITIALIZATION.
  s_date-sign = 'I'. s_date-option = 'BT'.
  s_date-low  = sy-datum - 30.
  s_date-high = sy-datum.
  APPEND s_date.

AT SELECTION-SCREEN.
  AUTHORITY-CHECK OBJECT 'S_CARRID'
    ID 'CARRID' FIELD p_carr
    ID 'ACTVT'  FIELD '03'.
  IF sy-subrc <> 0.
    MESSAGE |No authorisation for airline { p_carr }| TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  SELECT carrid, connid, fldate, price, currency
    FROM sflight
    WHERE carrid = @p_carr
      AND fldate IN @s_date
    INTO TABLE @DATA(flights).

  IF sy-subrc <> 0.
    MESSAGE 'No flights found' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv)
                              CHANGING  t_table      = flights ).
      alv->get_functions( )->set_all( abap_true ).
      alv->get_columns( )->set_optimize( abap_true ).
      alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_msg).
      MESSAGE lx_msg TYPE 'E'.
  ENDTRY.
```

## What each part does

| Piece | Purpose |
|---|---|
| `PARAMETERS` | One input field on the selection screen |
| `SELECT-OPTIONS` | A field with include/exclude **ranges** (for example 01.01 to 31.01). Use it with `IN` in `WHERE` |
| `INITIALIZATION` | Runs before the screen is shown: set defaults |
| `AT SELECTION-SCREEN` | Runs when the user presses Enter or executes: validate input |
| `START-OF-SELECTION` | The main processing starts here |
| `AUTHORITY-CHECK` | Verifies that the user may do this action |
| `MESSAGE` | Shows a message: `S` success, `I` info, `W` warning, `E` error, `A` abort |
| `cl_salv_table` | The standard **ALV** (list viewer) |

## Authorisations: not optional

Many reports expose company data. The **authority check** asks whether the user's roles grant a permission, and the result is in `sy-subrc` (0 = allowed). Rules:

1. Check **before** reading or changing data the user must not see.
2. Use an existing authorisation object when one fits. Ask your security colleague before creating a new one.
3. Never hide the check "because the screen is already restricted". A report can be called in other ways.

## ALV: the standard list

**ALV** (ABAP List Viewer) gives users sorting, filters, layouts, totals and export for free. `cl_salv_table` is the simplest way. You can set column titles, sort order, totals, hotspots and colours through its methods.

## Running in the background

Long reports should not run in dialog. Create a **variant** (a saved set of selection values, from the selection screen: `Goto > Variants`) and schedule a job with `SM36`. Check results in `SM37`. A job needs a **batch-capable program**: no popups and no dialog-only commands.

## Common mistakes

- Reading the whole table and then deleting rows in ABAP, instead of using `WHERE`.
- Missing authority check, or checking only after the data is already displayed.
- Using `WRITE` for large output when ALV is available.
- Hard-coding company codes or user names instead of selection parameters or configuration.

> ⚠️ **ABAP Cloud has no reports or selection screens.** The cloud equivalent is a RAP service with a Fiori app (next lesson). Learn reports to maintain existing systems and for the underlying skills, which transfer fully.

## Try it

Extend the report: add a `PARAMETERS p_top TYPE i DEFAULT 20` and show only the top N flights by price. Change the ALV column titles to something friendlier using `alv->get_columns( )->get_column( 'PRICE' )->set_short_text( 'Price' )`.

## Key takeaways

- `PARAMETERS` and `SELECT-OPTIONS` build the selection screen. `IN` applies the ranges.
- Validate input in `AT SELECTION-SCREEN` and run logic in `START-OF-SELECTION`.
- Use `AUTHORITY-CHECK` before exposing data.
- `cl_salv_table` gives a full ALV with little code. Long jobs belong in the background.$md$,
  35
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 6, 1,
  'What is the purpose of AUTHORITY-CHECK?',
  '["To format output", "To speed up SELECT", "To verify that the user has the permission for an action before proceeding", "To print the report"]', 2,
  'It checks the user authorisations. A non-zero sy-subrc means the user is not authorised.');
select public.seed_q('sap-abap', 6, 2,
  'Which statement lets a user enter a range such as 01.01 to 31.01 on the selection screen?',
  '["PARAMETERS", "DATA", "CONSTANTS", "SELECT-OPTIONS"]', 3,
  'SELECT-OPTIONS creates a range table. Use it with IN in the WHERE clause.');
select public.seed_q('sap-abap', 6, 3,
  'Which event is the right place to validate the input on the selection screen?',
  '["START-OF-SELECTION", "AT SELECTION-SCREEN", "END-OF-PAGE", "LOAD-OF-PROGRAM only"]', 1,
  'AT SELECTION-SCREEN runs when the user confirms the screen, so you can stop with an error before processing.');
select public.seed_q('sap-abap', 6, 4,
  'Where should a very long-running report normally run?',
  '["In dialog mode and hope it finishes", "As a background job scheduled with a variant", "On the presentation server only", "It should never run"]', 1,
  'Background jobs are designed for long runs. Dialog work processes have a time limit.');

-- ---------------------------------------------------------------------
-- Lesson 7
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 7, 'Module 4 · Modern ABAP', 'CDS views and the ABAP RESTful Application Programming Model (RAP)',
  'Define data models with CDS view entities, then build a transactional service with behaviour definitions and expose it as OData for a Fiori app.',
$md$## From tables to business objects

Modern ABAP separates **what the data is** (a model) from **how users see it** (a UI). Two technologies carry this:

- **CDS (Core Data Services)** to model the data.
- **RAP (ABAP RESTful Application Programming Model)** to add behaviour (create, update, validations, actions) and expose it as a service.

Together they are the foundation of ABAP Cloud and of most new SAP Fiori applications.

## CDS view entities

A **CDS view entity** is source code that defines a data set. It is created in ADT as a "data definition".

```abap
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Travel'
define root view entity ZI_Travel
  as select from ztravel
  association [0..1] to I_Customer as _Customer
    on $projection.CustomerId = _Customer.Customer
{
  key travel_id    as TravelId,
      customer_id  as CustomerId,
      description  as Description,
      total_price  as TotalPrice,
      currency_code as CurrencyCode,
      _Customer
}
```

Key ideas:

- `define root view entity` marks the top of a business object. Child entities use `define view entity` with a **composition** to the parent.
- **Aliases** (`as TravelId`) give clean business names.
- **Associations** declare relationships without joining until they are used. `_Customer` is exposed so consumers can read customer data on demand.
- **Annotations** (the `@` lines) add meaning: labels, UI behaviour, access control and more.
- Other useful features: calculated fields (`case`, `concat`), aggregates, parameters and **access control** (`DCL` source) so row-level security lives with the model.

## The RAP stack

| Layer | Artifact | Job |
|---|---|---|
| **Data model** | CDS view entity (`ZI_Travel`) | Defines the business object |
| **Behaviour** | **Behaviour definition** (BDEF) + behaviour implementation class | What can be done: create, update, delete, validations, determinations, actions |
| **Projection** | Projection view + projection behaviour | A use-case specific view of the object (for one app) |
| **UI** | Metadata extension (annotations) | Columns, filters, labels for **Fiori elements** |
| **Service** | **Service definition** + **service binding** | Exposes the projection as an **OData** service |

### Managed versus unmanaged

- **Managed:** the RAP framework handles the standard create/update/delete and saves to the database table for you. Best for new development.
- **Unmanaged:** you write the save logic yourself. Used to wrap existing code or APIs.

## A behaviour definition (simplified)

```abap
managed implementation in class zbp_i_travel unique;
strict ( 2 );

define behavior for ZI_Travel alias Travel
persistent table ztravel
lock master
authorization master ( instance )
{
  create;
  update;
  delete;

  field ( readonly : update ) TravelId;
  validation checkPrice on save { create; update; field TotalPrice; }

  mapping for ztravel
  {
    TravelId     = travel_id;
    CustomerId   = customer_id;
    Description  = description;
    TotalPrice   = total_price;
    CurrencyCode = currency_code;
  }
}
```

The **mapping** links the CDS aliases to the real table columns. A **validation** runs on save and can reject bad data. Its implementation, in the behaviour pool class:

```abap
METHOD checkPrice.
  READ ENTITIES OF zi_travel IN LOCAL MODE
    ENTITY Travel FIELDS ( TotalPrice ) WITH CORRESPONDING #( keys )
    RESULT DATA(travels).

  LOOP AT travels INTO DATA(travel) WHERE TotalPrice < 0.
    APPEND VALUE #( %tky = travel-%tky ) TO failed-travel.
    APPEND VALUE #( %tky = travel-%tky
                    %msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text     = 'Price must not be negative' ) )
           TO reported-travel.
  ENDLOOP.
ENDMETHOD.
```

`failed` marks which rows failed, and `reported` carries the user-facing message.

## Service and Fiori

```abap
define service ZUI_TRAVEL {
  expose ZC_Travel as Travel;
}
```

Create a **service binding** of type **OData V4 - UI**, activate it, and use **Preview** in ADT: a working Fiori elements list report and object page appear with almost no UI code. Annotations (in the CDS or a metadata extension) decide which columns, filters and buttons you see.

## Other RAP features to know the names of

- **Determinations** (calculate values on change or save), **actions** (custom buttons like "Approve"), **side effects** (refresh dependent fields).
- **Draft handling** (users can save work in progress).
- **Business events** and **unit tests for behaviour** (`TEST ENVIRONMENT` for the RAP framework).

> ⚠️ **The snippets here are deliberately simplified.** Exact syntax depends on the release, so use the code templates in ADT (`Ctrl+Space`) and the ABAP release documentation as the final authority.

## Try it

Using a sandbox ABAP Cloud system: create the table, the CDS view entity, a managed behaviour definition and a service binding for a simple "Book" object (id, title, price). Add a validation that rejects a price of zero or less. Open the preview and test both a valid and an invalid save.

## Key takeaways

- CDS models the data. RAP adds behaviour and exposes it as OData.
- Managed RAP saves automatically. Validations, determinations and actions add business rules.
- Projection, service definition and service binding finish the stack, and Fiori elements generates the UI from annotations.
- This is the ABAP Cloud model: released objects only, no direct table access in apps.$md$,
  40
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 7, 1,
  'What is the role of a behaviour definition in RAP?',
  '["It declares what operations and rules a business object supports, such as create, update and validations", "It defines the database table", "It only formats columns", "It creates the user"]', 0,
  'The behaviour definition describes the transactional behaviour of the business object.');
select public.seed_q('sap-abap', 7, 2,
  'In a managed RAP scenario, who performs the standard create, update and delete on the table?',
  '["Only the developer writing SQL by hand", "The framework does", "The browser", "Nobody"]', 1,
  'Managed scenarios let the RAP framework handle standard persistence. Unmanaged requires you to implement it.');
select public.seed_q('sap-abap', 7, 3,
  'What does a service binding of type OData V4 - UI provide?',
  '["A printer queue", "A SAP GUI transaction", "A way to expose a service so a Fiori elements app can consume it", "A new database"]', 2,
  'The binding publishes the service and lets you preview a generated Fiori elements app.');
select public.seed_q('sap-abap', 7, 4,
  'Why are associations useful in a CDS view entity?',
  '["They delete rows", "They make the view read-only forever", "They replace the primary key", "They declare relationships to other entities that are used only when needed"]', 3,
  'Associations expose related data without forcing a join unless a consumer actually uses it.');

-- ---------------------------------------------------------------------
-- Lesson 8
-- ---------------------------------------------------------------------
insert into public.lessons (course_id, position, module_title, title, summary, content_md, estimated_minutes)
select c.id, 8, 'Module 4 · Modern ABAP', 'Debugging, testing, performance and extending SAP safely',
  'Find bugs, prove code works with ABAP Unit, analyse performance, extend with BAdIs and release through transports.',
$md$## Debugging

The **ABAP debugger** lets you run code step by step and look at variables.

| Action | How |
|---|---|
| Set a breakpoint | Double-click the line margin in ADT, or `/h` in the classic command field to start the debugger |
| Step into / over / out | `F5` / `F6` / `F7` in ADT |
| Continue | `F8` |
| Inspect a variable | Hover it, or use the Variables view |
| Break only when something is true | Conditional breakpoint |
| Watch a variable change | Watchpoint |

For production-like errors, open `ST22` (**short dumps**). A dump shows the error type, the program line and the variable values at the moment it failed. It is your best starting point for "the system crashed".

> ⚠️ **Never debug in production to change data.** Changing variable values in the debugger bypasses checks and is both risky and usually forbidden by policy.

## Testing with ABAP Unit

Automated tests prove that your code works and keep proving it as the code changes.

```abap
CLASS ltc_account DEFINITION FINAL FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS deposit_increases_balance FOR TESTING.
    METHODS withdraw_too_much_fails   FOR TESTING.
ENDCLASS.

CLASS ltc_account IMPLEMENTATION.
  METHOD deposit_increases_balance.
    DATA(account) = NEW lcl_account( iv_owner = `Asha` ).
    account->deposit( 100 ).
    cl_abap_unit_assert=>assert_equals( act = account->get_balance( ) exp = 100 ).
  ENDMETHOD.

  METHOD withdraw_too_much_fails.
    DATA(account) = NEW lcl_account( iv_owner = `Asha` ).
    TRY.
        account->withdraw( 50 ).
        cl_abap_unit_assert=>fail( 'Expected an exception' ).
      CATCH lcx_insufficient_funds.
        " expected
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
```

Run with `Ctrl+Shift+F10` in ADT. Good tests are **small, independent, fast** and name the behaviour they check. Where code reads the database, use **test doubles** (for instance the ABAP SQL test double framework) so tests do not depend on real data.

## Finding performance problems

| Tool | Finds |
|---|---|
| **ABAP profiler / runtime analysis (`SAT`)** | Where the time goes in the program |
| **SQL trace (`ST05`)** | Slow or repeated database statements |
| **Code inspector / ABAP Test Cockpit (ATC)** | Rule violations: performance, security, clean-core compliance |

The usual culprits: SELECT inside loops, reading too many columns or rows, sorting repeatedly, and looking up by key in large standard tables.

## Extending SAP standard without modifying it

| Technique | Notes |
|---|---|
| **BAdI** (Business Add-In) | A defined place where SAP calls your implementation. Created in `SE19`. The preferred classic enhancement technique |
| **User exit / customer exit** | Older, fixed extension points |
| **Enhancement spots** | A framework that groups BAdIs and source-code plug-ins |
| **Key-user extensibility** | In-app custom fields and logic with no developer needed |
| **ABAP Cloud / side-by-side** | Use released APIs and events only (see the S/4HANA Basics course) |

**Do not modify SAP standard code.** A modification must be re-applied at every upgrade. The ATC can report modifications, and clean-core rules push toward released extension points.

## Clean ABAP habits

1. **Meaningful names**: `calculate_net_amount` beats `do_it`.
2. **Small methods** that do one thing.
3. **No obsolete statements** in new code: `MOVE`, `COMPUTE`, header lines, `FORM`, `TABLES`.
4. Prefer **inline declarations**, `NEW`, `VALUE`, string templates.
5. **Fail loudly** with exceptions rather than returning magic codes.
6. Comment **why**, not what.
7. Keep the report thin and logic in testable classes.

## Moving code safely

1. Develop in the development system, attach changes to a **transport request**.
2. Run **unit tests and ATC** before release.
3. **Release** the transport (`SE09`) and let the administrator import it to test, then production.
4. Test in the quality system. Fix forward with a new transport instead of editing production.

## Career checklist and interview topics

- Explain work processes, transports and the three-tier architecture.
- Standard, sorted and hashed tables: when to use which.
- Why SELECT in a loop is bad, and what FOR ALL ENTRIES pitfalls exist.
- Difference between classic ABAP and ABAP Cloud, and what **clean core** means.
- CDS view entity, RAP managed scenario, validation versus determination.
- How to debug a short dump and find a slow SQL statement.

## Try it

Write unit tests for a small class `lcl_discount` with a method `price_after_discount( iv_price, iv_qty )` that gives 10% off from quantity 10. Test the boundary values 9, 10 and 11. Then deliberately break the code and confirm the test fails.

## Key takeaways

- Debug with the debugger, read dumps in ST22 and measure with SAT and ST05.
- Prove behaviour with small ABAP Unit tests and use test doubles for the database.
- Extend through BAdIs, key-user tools or ABAP Cloud, and do not modify SAP standard.
- Clean ABAP and transports keep code readable and changes safe.$md$,
  35
from public.courses c where c.slug = 'sap-abap'
on conflict (course_id, position) do nothing;

select public.seed_q('sap-abap', 8, 1,
  'Where would you look first for the cause of a runtime crash in a classic system?',
  '["SE38 only", "The printer queue", "ST22 short dumps", "SM36"]', 2,
  'ST22 lists short dumps with the error type, program position and variable values.');
select public.seed_q('sap-abap', 8, 2,
  'Which tool shows slow or repeated database statements?',
  '["SE11", "SM37", "SQL trace (ST05)", "SE09"]', 2,
  'ST05 records database access so you can see slow statements and repeated calls.');
select public.seed_q('sap-abap', 8, 3,
  'What is the preferred way to add custom logic at a place SAP prepared for it?',
  '["Implement a BAdI", "Modify the SAP standard program", "Copy the program and rename it", "Edit the table directly"]', 0,
  'A BAdI is a defined extension point, so upgrades do not overwrite your code.');
select public.seed_q('sap-abap', 8, 4,
  'Which is a good property of a unit test?',
  '["It depends on live production data", "It tests ten things at once", "It needs manual input", "It is small, independent and fast"]', 3,
  'Reliable unit tests are focused, repeatable and quick to run.');
