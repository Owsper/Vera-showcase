# Vera - Church Management System

**A desktop-first church administration platform for people, giving, payments, accounting, events, reporting, and church-scoped configuration.**

Vera is a full-stack application built around a simple observation: most church software is either a web portal that treats finance as an afterthought, or a desktop accounting package that has never met a congregation. Vera joins the two. Staff manage members and households in one place, record a gift and its payment in a single flow, and see the result flow into accounts, funds, budgets, and reports without re-keying anything.

This repository is the **public showcase** for Vera. Most application source stays private, but the database schema, the HTTP surface and the token module are published here so the numbers in this report can be checked directly ([Verify the numbers](#verify-the-numbers)). Every screenshot uses demonstration data — no real member, donor, or financial records appear here.

> **Reviewer note — this repository has moved on since my CV.** My CV quotes **53 tables and 123 endpoints**, which was the state of the project on 6 November 2026. The schema published here today has **33 tables and 80 endpoints**, because I later consolidated the per-category income and expense tables into one `expenses` table and deleted the 44 endpoints that only served them. Nothing is hidden or retconned: the 53-table revision is preserved unchanged at git tag [`cv-2026-11-06`](https://github.com/Owsper/Vera-showcase/tree/cv-2026-11-06), [What changed since the CV](#what-changed-since-the-cv) gives the reason, the timeline and what did not change, and `python verify.py` re-counts the current revision from the files committed here. **This README is the whole report** — changelog, schema map, API inventory, decisions and self-audit — so there is nothing else to hunt for in other files.

---

## Contents

- [At a glance](#at-a-glance)
- [Verify the numbers](#verify-the-numbers)
- [What changed since the CV](#what-changed-since-the-cv)
- [What is published here, and what I recommend publishing next](#what-is-published-here-and-what-i-recommend-publishing-next)
- [The problem Vera solves](#the-problem-vera-solves)
- [Who it is for](#who-it-is-for)
- [Product tour](#product-tour)
  - [Dashboard](#dashboard)
  - [Members and families](#members-and-families)
  - [Donations and payments](#donations-and-payments)
  - [Expenses](#expenses)
  - [Finances](#finances)
  - [Events](#events)
  - [Reports](#reports)
  - [Settings](#settings)
- [Feature matrix](#feature-matrix)
- [Architecture](#architecture)
  - [Process model](#process-model)
  - [Request lifecycle](#request-lifecycle)
  - [Layered design](#layered-design)
  - [Project structure](#project-structure)
  - [Module map](#module-map)
- [Authentication, authorization, and multi-tenancy](#authentication-authorization-and-multi-tenancy)
- [Data model](#data-model)
- [API reference](#api-reference)
- [Engineering decisions](#engineering-decisions)
- [Design system and UI engineering](#design-system-and-ui-engineering)
- [Error handling and observability](#error-handling-and-observability)
- [The reporting and export pipeline](#the-reporting-and-export-pipeline)
- [Running Vera locally](#running-vera-locally)
- [A ten-minute review path](#a-ten-minute-review-path)
- [Testing and quality](#testing-and-quality)
- [Implementation status](#implementation-status)
- [Known limitations and hardening backlog](#known-limitations-and-hardening-backlog)
- [Roadmap](#roadmap)
- [What this project demonstrates](#what-this-project-demonstrates)
- [Source access](#source-access)
- [Glossary](#glossary)

---

## At a glance

| | |
|---|---|
| **Product** | Vera — church management system |
| **Type** | Desktop client + REST API + relational database |
| **Role** | Solo product engineer: requirements, data model, API, UI, reporting, packaging |
| **Client** | Python 3.10+, PySide6 6.11 (Qt 6) |
| **Backend** | FastAPI 0.141, Uvicorn, JSON over HTTP |
| **Database** | PostgreSQL, accessed with psycopg 3 (`dict_row`) |
| **Auth** | HS256 JWT, 1-hour expiry, bcrypt password hashes, HTTP Bearer |
| **Scale of the build** | 33 tables, 80 HTTP endpoints, 69 Python modules in `src/` (~39,700 lines) — see [Verify the numbers](#verify-the-numbers) |
| **Reporting** | Server-side queries; PDF via ReportLab, XLSX via openpyxl, CSV |
| **Packaging** | PyInstaller one-file Windows build, `_MEIPASS`-aware asset loading |
| **Status** | Active development. Source private. Live walkthrough available on request. |

The interface is a warm, editorial take on church administration: cream surfaces, gold accents, serif display type, and generous spacing. It is deliberately not a spreadsheet with a login screen.

---

## Verify the numbers

This page quotes counts, so the counts have something to be checked against. All of
the following is in this repository.

| Claim | Check it against | How |
|---|---|---|
| 33-table PostgreSQL schema | `db/schema.sql` — the full DDL, no rows | `python verify.py` |
| 80 REST endpoints | `api/routes/` — the seven router modules | `python verify.py` |
| 41 / 14 / 12 / 5 / 4 / 3 / 1 endpoints by router | the same modules, counted per file | `python verify.py` |
| Tenant identity taken from the token, never the request | `api/security/token_verifier.py`, `api/routes/login_routes.py` | read the files |
| HS256 token with a one-hour expiry; bcrypt password check | `api/security/token_gen.py`, `api/routes/login_routes.py` | read the files |
| A payment and its donation lines must agree | `sql/donation_reconciliation.sql` | run it against a database |
| Money as exact decimals, enums as `CHECK` constraints | `db/schema.sql` (`NUMERIC(10,2)`, `CHECK (...)`) | read the file |

```bash
python verify.py          # prints the count table
python verify.py --check  # exits non-zero if a count has drifted
```

`verify.py` uses only the standard library. It parses the DDL for `CREATE TABLE` and
the routers for `@router.<method>` decorators, so it needs no database and imports
nothing from the private application.

### What is published, and what is not

**Published:** the database DDL, the HTTP surface (all seven routers), the token module,
the reconciliation query, a demonstration dataset (`sql/demo_seed.sql`), four
screenshots, `verify.py`, and the policy files [`SECURITY.md`](SECURITY.md) and
[`LICENSE`](LICENSE). Every count, changelog entry and schema note those files used to
carry separately is now a section of this README, so a reviewer has one document to open.

**Still private:** the SQL and business logic in `src/server/database/`, and the PySide6
client (47 of the 69 Python modules, ~36,000 lines). The client is shown through the
screenshots and the module map below.

The complete inventory, with what I would publish next and in what order, is in
[What is published here, and what I recommend publishing next](#what-is-published-here-and-what-i-recommend-publishing-next).

Four consequences, stated plainly:

- The routers here are **review copies**. They import the private database layer, so
  they do not execute in this repository. Their value is that the endpoint list,
  request models, dependencies and status codes are real code rather than a README
  table.
- No live demo database and no report output is shipped, so nothing runs end-to-end
  from this repository. `sql/demo_seed.sql` is provided, but it was checked with a
  PostgreSQL parser and against the column list in `db/schema.sql` rather than executed
  against a running server, because nothing here runs in CI. Its ledger block predates
  the journal change and is called out in the demo dataset section. This verification covers
  the schema, the API surface and the shape of the seed — not runtime behaviour, and
  not generated PDFs, workbooks and CSVs.
- The PyInstaller one-file build is described but not shipped: no `.spec` file is
  published, so the packaging claim is not checkable from here.
- There are no automated tests in the private repository either, so nothing in the
  pipeline can be run here to demonstrate correctness. The README says so in
  [Testing and quality](#testing-and-quality) rather than implying otherwise.

The security modules are published with one edit: the signing-key environment variable
is named `JWT_SECRET`, matching the setup instructions, rather than the legacy name the
private build still reads.

---

## What changed since the CV

This section exists because a reviewer who opens the repository after reading my CV will
see different numbers, and that deserves a straight answer rather than a footnote.

| | My CV, submitted 6 November 2026 | This repository today |
|---|---:|---:|
| PostgreSQL tables | 53 | 33 |
| REST endpoints | 123 | 80 |
| Why they differ | one table per income and expense category | one `expenses` table, a double-entry journal, categories as data |
| The CV's revision | — | preserved unchanged at tag `cv-2026-11-06` |

**The short version.** The CV was submitted on 6 November 2026 against the schema as it
then stood: 53 tables and 123 endpoints. On 29 November 2026 I deliberately removed the
per-category income and expense tables — 22 tables and the 44 endpoints that read them —
and replaced them with one `expenses` table, the existing `transactions` ledger, and
categories as data. That brought the schema to 31 tables. Adding the missing
`fund_transfers` table made it 32, and replacing the flat `transactions` ledger with the
`journal_entries` / `journal_lines` pair took it to 33. On the API side the count fell
from 123 to 80: 44 category endpoints were deleted, two fund-transfer endpoints and one
household-registration endpoint were added.

One thing is worth being precise about: those 44 endpoints were CRUD wrappers around the
category tables, and the client never surfaced any of them. Removing them cost nothing
that a user could do, but it does mean non-gift income has no capture API today. That is
tracked as the next item in the backlog rather than papered over with a claim that
nothing was lost.

| Date | Revision you can check out | Tables | Endpoints | What happened |
|---|---|---:|---:|---|
| 2026-11-06 | tag `cv-2026-11-06` (`0fa7d69`) | 53 | 123 | The schema and routers quoted in my CV |
| 2026-11-07 | private history | 53 | 123 | `events` table rewritten with its full field set for event management |
| 2026-11-29 | `e0cab3d` | 32 | 79 | 22 category tables and their 44 endpoints removed (53 → 31); `church_id` renamed to `ch_id`; column names standardised; the missing `fund_transfers` table added (31 → 32) |
| 2026-11-29 | `276109b` | 32 | 79 | Demo seed, security policy, licence, and the consolidated README |
| 2026-12-04 | private history | 33 | 80 | `journal_entries` and `journal_lines` added, the flat `transactions` ledger retired; `/member/create_household` added, taking the member router to 12 endpoints |

The individual commits behind the 29 November and 4 December changes (the category
removal, the column rename, the `fund_transfers` fix, the journal tables) were made in the
private repository, so their hashes
are not in this history. What is published here is the two ends of that work — the
`cv-2026-11-06` tag and the current state — and the diff between them is the complete
record. The dates are the dates of the work, not of the showcase snapshot.

### Why the category tables were removed

This is a reversal of a decision the old version of this README defended (a
category-specific table per income and expense type). The reversal is the most
substantive engineering change since the CV, so here is the reasoning in full.

The original design gave each category its own table so that each record could carry
category-specific columns:

| Group | Tables removed | Why they were wrong |
|---|---|---|
| Income | `income_donations`, `income_tithes`, `income_service_revenue`, `income_membership_fees`, `income_rental`, `income_interest`, `income_investment`, `income_sales_revenue`, `income_other` (9) | Every one of them stored the same fields: an amount, a date, an account, a description. The category was the only difference, so nine tables encoded one fact as nine schemas. |
| Expense | `expense_salaries`, `expense_utilities`, `expense_rent_leases`, `expense_office`, `expense_repair_maintenance`, `expense_travel_transportation`, `expense_ministry_programs`, `expense_events`, `expense_printing_supplies`, `expense_insurance`, `expense_taxes_fees`, `expense_donations_grants_given`, `expense_other` (13) | Same problem, and worse for reporting: a profit-and-loss query had to union thirteen tables, and adding a category meant changing the schema, the data layer and the client. |

Three concrete costs made the decision easy to reverse:

1. **Every report was a union.** Spending by category meant `UNION ALL` across thirteen
   tables, and every new filter touched all of them.
2. **Adding a category was a migration.** Expense categories are business configuration,
   not schema. A treasurer who wants "Missions travel" should not need a schema change.
3. **44 of 123 endpoints were mechanical duplication.** Each category had a `create_`
   and a `get_` endpoint that differed only in the table name.

**What replaced them.** A single `expenses` table with a `category` column and an
`expense_purposes` list for configurable naming. Income is now modelled where it belongs
in a double-entry system — a journal line against a chart-of-accounts entry —
although the capture surface for it is still to be built. Categories are rows, not
tables. The full endpoint list in [API reference](#api-reference) shows the result: a
41-endpoint finance router covering accounts, transfers, funds and the ledger, with none
of the duplication.

I did not hide the deleted code: the tagged revision still contains it, and the diff
between `cv-2026-11-06` and `main` is the record of the change.

### Why the CV does not mention it

The CV is a snapshot of the project on 6 November, and these changes landed 23 days
later, after it was sent. Rather than quietly update the repository and let a reviewer
find a mismatch, the old revision is tagged, the delta is documented in this section, and
`verify.py` prints the real counts for whichever revision is checked out.

### Other changes since the CV

| Change | Effect |
|---|---|
| Events field set completed | The events page can show date, time, location and category instead of placeholders |
| Chevron and status icons added as SVG assets | Consistent rendering across DPI settings, and less drawing code in the client |
| Column names standardised | `church_id` became `ch_id` on every table, so queries, payloads and routes use the same name |
| SMTP credentials masked in the legacy email module | The value is gone from the current tree, but it remains in history and **must be revoked at the provider** |
| README rewritten as one document | Every number now has a file and a command behind it, and the whole story is here rather than spread across five other files |

### What did not change

These hold in both revisions, which is why the CV's substance is still accurate:

- Desktop PySide6 client, FastAPI backend, PostgreSQL, three tiers, one contract.
- Tenant identity comes from the JWT (`ch_id`) and never from the request body.
- HS256 tokens with a one-hour expiry; bcrypt password verification.
- A payment is one money event; donations are per-purpose lines that must sum to it.
- Money is `NUMERIC(10,2)`; enumerations are `CHECK` constraints.
- Transfers are double-entry with a balance check and a rollback.
- Reports are generated against the server and exported as PDF, XLSX and CSV.
- The product is in active development, and the limitations are listed rather than hidden.

### Reading the diff

```bash
git tag -l                                                      # cv-2026-11-06
git show cv-2026-11-06:db/schema.sql | grep -c "CREATE TABLE"   # 53
git diff --stat cv-2026-11-06 main                              # what moved
git diff cv-2026-11-06 main -- api/routes/                      # 44 category endpoints gone
git diff cv-2026-11-06 main -- db/schema.sql                    # 22 tables gone, ch_id rename
```

---

## What is published here, and what I recommend publishing next

Everything below is about making the claims in this report checkable. The list mixes
what is already here with what is still missing, and marks which is which.

**Published today:** the full PostgreSQL DDL (`db/schema.sql`), all seven router modules
(`api/routes/`) and the token module (`api/security/`), a demonstration dataset
(`sql/demo_seed.sql`), four screenshots, the reconciliation query, `verify.py`,
`SECURITY.md` and `LICENSE`.

**Recommended next, in the order I would do it:**

| Artifact | Why it is worth publishing | Effort |
|---|---|---|
| Sample report outputs — one PDF, one XLSX, one CSV | The reporting and export pipeline is the strongest claim in this README and currently the least checkable. Three real files turn it into evidence. | Low |
| Screenshots of the remaining surfaces — dashboard, expenses, events, reports, settings, login, add-member wizard, fund transfer | Four screenshots cover members, donations, finances and budgets. The report page is described at length but never shown. | Low |
| One self-contained report (this README) | The changelog, schema map and API inventory used to live in separate files; they are sections here now, so a reviewer reads one document instead of five. | Done |
| A short screen recording, 60–90 seconds | Shows the client is a running Qt application, not mock-ups. Highest signal per byte of anything on this list. | Medium |
| The PyInstaller `.spec` file and a build log | The packaging claim is described and currently untestable. Publishing the spec makes it reproducible. | Low |
| A demo seed script and fixture data (`sql/demo_seed.sql`, added) | Lets someone stand the stack up and click through it, instead of landing on an empty state. Invented names only, with the arithmetic written out. | Done |
| `SECURITY.md` and a licence (`SECURITY.md`, `LICENSE`, added) | Signals how to report a vulnerability, and what a reviewer may do with the code. | Done |

**Deliberately not published:** the client source, the private database layer, `.env`,
any real member or donor data, and the email module. None of it is needed to verify the
claims above, and two of them would be a liability.

**Licensing and reporting.** The files published here are under the MIT licence — see
[`LICENSE`](LICENSE). That covers this snapshot only, not the private application.
Suspected vulnerabilities go through [`SECURITY.md`](SECURITY.md), which also lists what
is known and deliberately out of scope, so the same gaps are not reported twice.

**One caveat to state before anything else is published:** the private history contains
a hard-coded Gmail address and app password in `src/client/email_service.py`, present
since an early commit. The value has since been masked in the current code, but masking
it does not revoke it — the credential must be revoked at the provider. That is the
first cleanup item before the repository is opened further.

---

## The problem Vera solves

A church office typically runs on a patchwork of tools: a spreadsheet for members, a folder of offering counts, a separate accounting package for the books, and email for everything else. That split creates three recurring failures.

1. **Giving and accounting disagree.** A donation is recorded once for the donor receipt and again for the ledger. Payment methods, funds, and budget lines drift apart because nothing links them.
2. **People are invisible to finance.** A treasurer can see that $4,000 came in, but not that it came from twelve first-time guests, or that half of it was designated for a building fund that is already over budget.
3. **Operational knowledge is trapped.** Which account receives card gifts? Which purpose belongs to which fund? Who approved this expense? The answers live in someone's head.

Vera treats the church as one connected system. A donation is not just an amount — it is a donor, a purpose, a fund, a payment method, a deposit account, and an audit trail. Recording it once makes all of those true at the same time.

### Design principles

| Principle | What it means in the product |
|---|---|
| **One action, one record** | A gift and its payment are captured together; the donation line, payment, and account routing are committed as one workflow. |
| **Finance is a first-class citizen** | Accounts, chart of accounts, transfers, funds, and budgets are modelled properly rather than bolted on. |
| **Every church is isolated** | All business data is scoped by `ch_id` derived from the authenticated session, not from client input. |
| **Show the state honestly** | Preview data is labelled as preview. Empty states explain what is missing. Failed requests surface a retry path. |
| **Reports are a product, not an export** | Filters, grouping, KPI summaries, document preview, design controls, and saved setups are part of the reporting experience. |

---

## Who it is for

| User | Primary jobs |
|---|---|
| **Church administrator** | Maintain the member directory and households; keep ministry and contact details current. |
| **Finance officer / treasurer** | Record giving, route payments to accounts, reconcile transfers, track fund balances and budgets. |
| **Pastor / ministry lead** | See giving trends and event activity; understand which funds and purposes are healthy. |
| **Data-entry volunteer** | Record donations and expenses quickly with searchable donors and guided forms. |

The product assumes a single administrative role today. The data model and token already carry a role, but route-level authorization is deliberately deferred (see [Known limitations](#known-limitations-and-hardening-backlog)).

---

## Product tour

### Shell and navigation

After login, Vera opens a persistent shell: a dark sidebar with grouped navigation, a content header, and a stacked page area. Sections expand with an animated accordion, so Finances can expose Accounts, Journal, Funds, and Budgets without flooding the sidebar.

| Group | Pages |
|---|---|
| Overview | Dashboard |
| People | Members |
| Giving | Donations, Expenses |
| Money | Finances → Accounts · Journal · Funds · Budgets |
| Church life | Events |
| Output | Reports |
| Administration | Settings, Logout |

The window is resizable with sensible minimum sizes, the shell keeps a single `QStackedWidget`, and pages refresh through Qt signals rather than tight polling.

### Dashboard

The dashboard is the intended landing view: a time-aware greeting, the current date, and eight tiles — net balance, cash in hand, bank balance, total members, donations this month and this year, and expenses this month and this year.

**Current state:** the layout, typography, and tile system are complete; the aggregation endpoint is not yet wired, so the values render as zero. This is called out openly rather than presented as live data. The dashboard is the clearest next milestone because the underlying tables and queries already exist.

### Members and families

![Members page](docs/screenshots/MembersPage.png)

The members page is a searchable directory built for a front desk, not a database browser.

- **Search and suggestions.** A search field filters by name, email, or phone, with a `QCompleter` offering member names as you type. A result count updates live.
- **Row-card results.** Each member appears as a calm row card with initials, name, contact details, household, and status rather than a cramped table.
- **Profile side panel.** Selecting a member opens a detail panel with personal, contact, household, church, and emergency information.
- **Edit member.** A dedicated dialog updates the record and refreshes the list.
- **Add Member wizard.** A five-step flow — personal, contact, household, church, review — collects baptism, ministry involvement, emergency contact, and notes. Household handling supports no family, an existing family, or a new family created inline, plus multiple household members.
- **Empty and error states.** No results, no members, and failed loads each get a purposeful message instead of a blank area.

Families are first-class records, not a text field: a family has a name and members reference it, which makes household reporting and directory grouping possible.

### Donations and payments

![Donations page](docs/screenshots/DonationPage.png)

The donation flow is the heart of the product.

1. **Choose the donor type.** Member or Guest. Member search reuses the directory with a profile preview; guests get a short first name, last name, email, phone, and notes form.
2. **Add donation lines.** Each line has a purpose, an optional fund, and an amount. Lines accumulate into a running total, so a single gift can be split across tithe, missions, and building fund.
3. **Continue to payment.** The payment dialog collects the method — cash, card, cheque, or online — and method-specific details: cash tender and change validation, card type and last four digits, cheque number and bank, or online provider and reference.
4. **Validate and commit.** Reference numbers are checked for uniqueness before submission. The payment is created first, then one donation row per line is written against that payment. The account routing configured in Settings determines where the money lands.
5. **Return to the page.** The flow resets, the accounts view refreshes, and the donation appears at the top of the recent list.

The recent-donations panel is explicitly labelled **“Preview data — the server feed is not connected yet.”** Newly recorded donations are prepended locally, so the interaction is demonstrable while the list endpoint is still pending. That label is a product decision: never let placeholder data masquerade as a system of record.

> **Implementation note.** The capture UI, validation, payment table, donation table, and endpoints are in place, but the final commit currently fails: the payment dialog resolves its deposit account through `get_connected_account_id`, which still queries a legacy `settings_finance` table absent from the current schema. Settings, meanwhile, writes the newer `payment_method_routing` table. Reconciling those two is the top correctness fix and is called out in the backlog.

### Expenses

The expense page mirrors the donation page's care. The form captures date, amount, purpose, category, payment method, payee, bill or invoice number, approver, description, and an internal note. Recent expenses are read from the reporting API and summarised in tiles.

**Current state:** the capture form is complete and validated in the client, but the create-expense endpoint is not yet wired, so submissions are not persisted. This is a known gap, documented rather than hidden.

### Finances

Finances is a four-tab accounting workspace: Accounts, Journal, Funds, and Budgets.

![Finances page](docs/screenshots/FinancePage.png)

**Accounts.** Accounts are grouped by category with search, type filters, and a detail panel. The add-account dialog is type-aware and changes its fields for each account family:

- Cash and bank
- Savings
- Fixed deposits (principal, rate, term, maturity)
- Loans (lender, principal, rate, term)
- Credit cards (issuer, limit, due day)
- Accrued expenses and other liabilities
- Unrestricted, restricted, and designated net assets
- Retained earnings and other equity
- Income and expense headers

Each family has its own subform and validation, so the dialog stays comprehensible as the chart of accounts grows.

**Journal.** A double-entry ledger: an entry header (date, type, status, reference, memo, who logged it) and one or more lines, each with an account, optional fund, debit or credit, and description. The tab — renamed from Transactions to Journal — groups ledger rows by day, with type filters and a search across reference, note, account and fund. It still reads `/finance/get_transactions`, and that route and its transfer dialog still target the retired `transactions` table, so the page is part of the migration tracked in [Known limitations](#known-limitations-and-hardening-backlog).

**Funds.** Fund cards show name, code, type and description. Funds can be created and listed. Fund-to-fund transfers are persisted in `fund_transfers` and listed with both fund names, but balances are derived from giving and are not yet recalculated from transfers — that is the remaining half of the feature.

**Budgets.** Annual line items show Budgeted, Actual, Remaining, and a progress indicator.

![Budgets sub-page](docs/screenshots/BudgetSubPage.png)

Actuals are computed from donations inside the budget's date range, so the budget view reflects giving rather than a manually maintained number.

### Events

The events page is a working CRUD surface: KPI tiles for upcoming and total events, event cards with date, time, location, and category, a spotlight panel for the selected event, and an add-event dialog. List, create, and detail are wired to the API; update and delete endpoints exist on the server.

### Reports

Reporting is the most developed client surface and deserves its own section.

- **Two report families:** giving and expenses.
- **Filters:** date range with presets, fund, purpose, payment method, donor type, expense category, and expense purpose, plus an advanced panel.
- **Generation against the server,** not client-side filtering of a preloaded list.
- **KPI strip:** entries, total, average, and unique donors for giving; entries, total spend, average entry, and top category for expenses.
- **Table view and document view.** A virtualised-looking results table with sorting, grouping, and density controls, plus a paginated document preview that resembles the printed report.
- **Column control.** Analysts can hide and reorder columns for the view they need.
- **Design controls.** Report title, subtitle, accent colour, logo, and layout options drive the PDF preview.
- **Exports:** PDF (ReportLab), XLSX (openpyxl), and CSV, written to an `exports/` folder with generated filenames.
- **Saved setup.** The chosen configuration persists per user through `QSettings`, so the next report opens the way it was left.

The PDF is a real designed document: cover block, summary metrics, breakdown table, detail table, and footer, built with ReportLab primitives rather than a screenshot of the UI.

### Settings

Settings is split into General, Manage Lists, and Finance.

- **General** is an intentional empty state (“No preferences available yet”) rather than fake toggles.
- **Manage Lists** maintains donation purposes and expense purposes, including fund assignment and optional annual budget allocation. Budget creation lives here because a budget is meaningful only in the context of a purpose.
- **Finance** maps each payment method to a deposit account and persists the routing. This is what makes “where did the card gift go?” a configuration answer instead of a code change.

---

## Feature matrix

| Capability | Desktop UI | API | Persistence | Notes |
|---|---|---|---|---|
| Login and session | Yes | Yes | Yes | JWT in memory, 1-hour expiry |
| Member directory | Yes | Yes | Yes | Search, profile, edit |
| Households / families | Yes | Yes | Yes | Create, assign, rename |
| Add member wizard | Yes | Yes | Yes | Five steps; household saved with the member in one transaction |
| Donation capture | Yes | Yes | Ready | Multi-line, member or guest; commit blocked by routing lookup |
| Payment capture | Yes | Yes | Ready | Four methods, reference checks; same blocker |
| Payment-to-account routing | Yes | Partial | Yes | Settings writes routing; donation path still reads a legacy table |
| Recent donations feed | Preview | No list endpoint | — | Clearly labelled preview |
| Expense capture | Yes | Pending | Pending | Form complete, endpoint missing |
| Accounts and sub-accounts | Yes | Yes | Yes | 13 account families |
| Chart of accounts | Yes | Yes | Yes | Hierarchical read view |
| Account transfers | Yes | Yes | Partial | Balance check and double entry; writes still target the retired `transactions` table |
| Journal (double-entry ledger) | Yes | Partial | Yes | Header plus debit/credit lines in the schema; page and transfer dialog still read the retired table |
| Funds | Yes | Yes | Yes | Create and read |
| Fund transfers | Partial | Yes | Yes | Transfer persisted and listed; balances not recalculated |
| Budgets | Yes | Yes | Yes | Actuals from donations |
| Events | Yes | Yes | Yes | List, create, detail; update/delete API |
| Giving reports | Yes | Yes | — | Server-generated |
| Expense reports | Yes | Yes | — | Server-generated |
| PDF / XLSX / CSV export | Yes | — | Files | Local `exports/` folder |
| Donation / expense purposes | Yes | Yes | Yes | Settings lists |
| Dashboard metrics | Layout only | Pending | — | Tiles show zero |
| Email receipts | Legacy module | Not wired | — | Scheduled for review |
| Role-based authorization | No | No | Partial | Role claim exists, not enforced |

---

## Architecture

Vera is a three-tier application. The desktop client never touches PostgreSQL; the API is the only door to the data. The diagram below is Mermaid source rather than a PNG, so it cannot drift out of date without the change showing in the diff.

```mermaid
flowchart LR
    subgraph C["PySide6 desktop client"]
        c1["Login, in-memory JWT session"]
        c2["Members · donations · finance · reports"]
    end
    subgraph A["FastAPI backend"]
        a1["Seven routers"]
        a2["get_current_user → ch_id, role"]
        a3["Database modules → psycopg 3"]
        a4["Exception handlers → application_logs"]
    end
    subgraph D["PostgreSQL"]
        d1["33 tables · NUMERIC money · audit columns"]
    end
    C -->|"HTTP/JSON · Bearer JWT"| A
    A -->|"parameterised SQL · dict rows"| D
```

### Process model

```
┌──────────────────────────────────────────────────────────────┐
│  PySide6 desktop client (one OS process)                     │
│                                                              │
│  LoginWindow → Session (in-memory JWT) → MainWindow          │
│      ├─ Dashboard      ├─ Members        ├─ Donations        │
│      ├─ Expenses       ├─ Finances       ├─ Events           │
│      ├─ Reports        └─ Settings                           │
│                                                              │
│  api/ wrappers → api_request() → requests → HTTP/JSON        │
└───────────────────────────┬──────────────────────────────────┘
                            │  Authorization: Bearer <JWT>
                            ▼
┌──────────────────────────────────────────────────────────────┐
│  FastAPI + Uvicorn (separate process)                        │
│                                                              │
│  routers → security dependency → database modules → psycopg  │
│  exception handlers → application_logs                       │
└───────────────────────────┬──────────────────────────────────┘
                            │  SQL, dict rows, explicit commit
                            ▼
┌──────────────────────────────────────────────────────────────┐
│  PostgreSQL                                                  │
│  33 tables · church-scoped rows · NUMERIC money · audit cols │
└──────────────────────────────────────────────────────────────┘
```

Two processes, one contract. The client can run on a workstation while the API and database live on a server; today the base URL defaults to `http://127.0.0.1:8000`.

### Request lifecycle

A single click on “Save member” travels through the system like this:

1. **Widget collects input.** The dialog validates required fields and builds a plain dictionary.
2. **API wrapper serialises it.** `src/client/api/member_api.py` posts JSON to the endpoint via the shared `api_request()` helper.
3. **Session supplies identity.** The helper attaches `Authorization: Bearer <token>` from the in-memory session. No token is written to disk.
4. **FastAPI routes the request.** The router accepts a JSON body and declares a `Depends(get_current_user)` guard.
5. **Token is verified.** The guard decodes the HS256 token, checks expiry, and returns claims: `user_id`, `email`, `ch_id`, `role`.
6. **The route calls a database function.** It passes `ch_id` and `logged_by` explicitly; it does not read them from the request body.
7. **The database module opens a connection.** It uses `psycopg` with `dict_row`, executes parameterised SQL, commits explicitly, and closes in `finally`.
8. **The route returns JSON.** Lists and dictionaries go back as-is; failures raise `HTTPException`.
9. **The client normalises the response.** `api_request()` wraps the result in `{success, status_code, message, data}` so every page handles success and failure the same way.
10. **The page updates.** On success it refreshes the affected model or emits a signal; on failure it shows an inline banner or dialog with a retry path.
11. **Errors are logged.** Any unhandled exception is caught by a global handler, written to `application_logs` with method, URL, IP, user/church context, and traceback, and returned as a generic 500.

### Layered design

| Layer | Responsibility | Example |
|---|---|---|
| **Pages and dialogs** | Layout, input validation, user feedback | `members_page.py`, `payment_page.py` |
| **Client API wrappers** | One function per endpoint, typed payloads | `api/finance_api.py` |
| **HTTP helper** | Base URL, headers, timeout, response envelope | `api/api_config.py` |
| **Session** | Holds the JWT and current user for the process lifetime | `session.py` |
| **Routers** | HTTP shape, request models, status codes | `routes/finance_routes.py` |
| **Security** | Token creation, verification, current-user dependency | `security/token_gen.py`, `token_verifier.py` |
| **Database modules** | SQL, transactions, row mapping | `database/finance_db.py` |
| **Schema** | Tables, constraints, indexes, seed shape | `database/schema.sql` |

The separation is intentional: routers do not contain SQL, pages do not contain HTTP details, and database functions do not know about FastAPI.

### Project structure

```
Vera/
├── assets/                        # Logo, icons, fonts
├── docs/                          # Architecture and schema references
├── exports/                       # Generated PDF / XLSX / CSV reports
├── requirements.txt
├── src/
│   ├── client/
│   │   ├── main.py                # QApplication entry point
│   │   ├── login.py               # Branded login window
│   │   ├── session.py             # In-memory session
│   │   ├── main_window.py         # Shell, sidebar, page stack
│   │   ├── api/                   # One wrapper module per domain
│   │   ├── member/                # Directory, profile, add/edit dialogs
│   │   ├── donation/              # Donation capture and payment flow
│   │   ├── expense/               # Expense capture
│   │   ├── finance/               # Accounts, journal, funds, budgets
│   │   ├── event/                 # Event list and dialogs
│   │   ├── report/                # Report builder, preview, exporters
│   │   ├── settings/              # Lists, routing, preferences
│   │   └── local_lib/             # Reusable widgets, dialogs, styles
│   └── server/
│       ├── main.py                # FastAPI app, routers, exception handlers
│       ├── init_db.py             # Schema initialisation entry point
│       ├── validation.py          # Shared field validators + Pydantic request models
│       ├── security/              # JWT creation and verification
│       ├── routes/                # auth, members, donation, events,
│       │                          # finance, report, settings
│       └── database/              # schema.sql + one module per domain
└── system_flowchart.mmd           # End-to-end flow diagram
```

That is the private repository. In this showcase only `db/`, `api/`, `docs/`, `sql/`,
`verify.py` and this README are present.

### Module map

| Module | Files | What it owns |
|---|---|---|
| **Shell** | `main_window.py` | Sidebar, animated groups, page stack, logout |
| **Auth** | `login.py`, `session.py`, `api/login_api.py` | Credentials, token storage, session |
| **Members** | `members_page.py`, `add_member_dialog.py`, `member_card_view_row.py` | Directory, household registration, profiles |
| **Donations** | `donation_page.py`, `payment_page.py` | Donor selection, line items, payment methods |
| **Expenses** | `expense_page.py` | Expense capture and recent activity |
| **Accounts** | `accounts_page.py` (2,877 lines), `add_account_dialog.py` | 13 account families, chart-of-accounts view, and their subforms |
| **Journal** | `transactions_page.py` (1,561 lines) | Ledger view; account and fund transfer dialogs |
| **Funds** | `funds_page.py`, `add_fund_dialog.py` | Fund cards and creation |
| **Budgets** | `budgets_page.py`, `budget_row_card.py` | Budget vs actual with progress |
| **Events** | `event_page.py`, `add_event_dialog.py` | Event cards, detail, creation |
| **Reports** | `report_page.py` (3,266 lines) | Filters, preview, PDF/XLSX/CSV export |
| **Settings** | `settings_page.py`, `general_settings_page.py`, `manage_lists_page.py`, `finance_settings_page.py`, `add_purpose_dialog.py` | Lists, budgets, payment routing, preferences |
| **API** | `routes/*.py` | 80 endpoints across seven routers |
| **Data** | `database/*.py` | SQL, transactions, row mapping |
| **Security** | `security/*.py` | HS256 tokens, bcrypt verification |

---

## Authentication, authorization, and multi-tenancy

### Login

Authentication is a single endpoint: `POST /auth/login` with an email and password. The server looks up the user, verifies the password against a bcrypt hash, and issues a JWT signed with HS256. The token contains:

| Claim | Purpose |
|---|---|
| `user_id` | Identity and `logged_by` audit value |
| `email` | Display and log context |
| `ch_id` | Tenant boundary for every query |
| `role` | Present in the token; not yet enforced per route |
| `exp` | One-hour expiry |

Every other endpoint depends on `get_current_user`, which uses FastAPI's `HTTPBearer` security scheme, decodes the token, rejects invalid or expired credentials with `401`, and returns the claims to the route.

### Session handling

The client stores the token **in memory only**. It is not written to `QSettings`, a file, or the registry. Closing the application ends the session, and the next launch requires a fresh login. While this is less convenient than persistent refresh tokens, it is the safer default for a shared office workstation.

On expiry, the API returns `401`; the client shows a login-required state rather than silently failing. There is no refresh-token flow yet.

### Login auditing

Successful sign-ins are written to `login_logs` with the user, church, email, IP address, user agent, timestamp, and a success flag. Recording failed attempts is a tracked gap: it belongs in `login_logs` too, but the current route raises before it writes.

### Tenant isolation

The core rule is simple: **the church is taken from the token, never from the request.** A route receives `current_user`, reads `ch_id`, and passes it to the database function. A malicious client cannot ask for another church's members by changing a JSON field.

Mutating rows also record `logged_by`, the authenticated user's ID. That column appears on members, donations, payments, accounts, transfers, journal entries, funds, budgets, and events, giving each record a human owner.

There are two honest caveats:

1. Some legacy read helpers fetch a row by primary key without also filtering on `ch_id`. They are not reachable with arbitrary IDs from the current UI, but they should be tightened before any multi-tenant deployment.
2. Authorization stops at authentication. Every authenticated user can call every endpoint. The `role` claim is the hook for the next step, not a working permission system.

Both are tracked in the [hardening backlog](#known-limitations-and-hardening-backlog).

### Secret handling

Database credentials and the JWT signing key live in a server-side `.env` file. They are not committed and not bundled into the client. The client knows only the API base URL.

The private build still reads the signing key from a legacy variable name inherited from early development; renaming it is on the pre-release cleanup list. Public setup instructions use the neutral `JWT_SECRET` name, and no real secret values appear in this repository.

---

## Data model

The schema is defined in a single `schema.sql` file: **33 tables**, explicit types, check constraints for enumerations, and `NUMERIC(10,2)` for money. It is applied in one pass to a fresh database. The count is 33 rather than the 53 quoted by my CV because the per-category income and expense tables were consolidated — see [What changed since the CV](#what-changed-since-the-cv). Every table is listed with the group it belongs to in [Table groups](#table-groups) below.

### Conventions

| Convention | Rationale |
|---|---|
| Surrogate integer primary keys (`member_id`, `donation_id`, …) | Stable references, simple joins, readable URLs |
| `ch_id` on every business table | Tenant scoping at the row level |
| `NUMERIC(10,2)` for money | Exact decimal storage; no floating-point drift in the database |
| `DATE` for business dates, `TIMESTAMPTZ` for audit timestamps | Dates are calendar facts; timestamps are instants |
| `CHECK` constraints for status, method, type, and category | Invalid states are rejected at the database boundary |
| `logged_by` on mutable business rows | Human accountability |
| Descriptive table names (`payment_method_routing`, `fund_transfers`, `donation_purposes`) | Self-documenting schema during review and reporting |
| Categories as data, not tables | `expenses.category` plus the `expense_purposes` list; a new category is a row, not a migration |
| Application-enforced relationships | Most tables deliberately omit foreign keys; integrity is handled in the data layer (see trade-off below) |

### Table groups

| Group | Tables | Purpose |
|---|---|---|
| **Tenancy and identity** | `churches`, `users`, `subscriptions`, `login_logs`, `application_logs` | Organisations, accounts, plan metadata, access and error audit |
| **People** | `members`, `families` | Directory, households, contact and pastoral details |
| **Giving** | `donations`, `donation_payments`, `donation_purposes`, `funds`, `fund_transfers`, `budgets` | Gift lines, payment headers, designations, fund balances, fund-to-fund movement, annual plans |
| **Accounting core** | `accounts`, `account_transfers` | Chart of accounts and account transfers |
| **Journal** | `journal_entries`, `journal_lines` | Double-entry ledger: entry header plus debit/credit lines, with reversal links and source-row references |
| **Account detail** | `bank_accounts`, `savings_accounts`, `fixed_deposits`, `loans`, `credit_cards`, `accrued_expenses`, `other_liabilities` | Type-specific attributes for asset and liability accounts |
| **Net assets and equity** | `unrestricted_net_assets`, `restricted_net_assets`, `designated_net_assets`, `retained_earnings`, `other_equity` | Fund accounting and equity structure |
| **Operations** | `expenses`, `expense_purposes`, `events`, `payment_method_routing` | Day-to-day spending in one table with a `category` column, configurable lists, church calendar, deposit routing |

That is 33 tables in total. The nine `income_*` and thirteen `expense_*` category
tables that my CV counted are gone — [the reasoning is here](#why-the-category-tables-were-removed).

### Core relationships

```mermaid
erDiagram
    CHURCHES ||--o{ USERS : employs
    CHURCHES ||--o{ MEMBERS : has
    CHURCHES ||--o{ FAMILIES : has
    CHURCHES ||--o{ DONATIONS : receives
    CHURCHES ||--o{ ACCOUNTS : owns
    CHURCHES ||--o{ FUNDS : defines
    CHURCHES ||--o{ EVENTS : hosts

    FAMILIES ||--o{ MEMBERS : groups

    MEMBERS ||--o{ DONATIONS : gives
    DONATION_PURPOSES ||--o{ DONATIONS : designates
    DONATION_PURPOSES ||--o{ BUDGETS : plans
    FUNDS ||--o{ DONATIONS : receives
    FUNDS ||--o{ FUND_TRANSFERS : moves_from_and_to
    DONATION_PAYMENTS ||--o{ DONATIONS : settles
    DONATION_PAYMENTS }o--|| ACCOUNTS : deposits_into

    ACCOUNTS ||--o{ TRANSACTIONS : records
    ACCOUNT_TRANSFERS ||--o{ TRANSACTIONS : posts
    ACCOUNTS ||--o{ ACCOUNT_TRANSFERS : source_and_target

    ACCOUNTS ||--o| BANK_ACCOUNTS : detail
    ACCOUNTS ||--o| SAVINGS_ACCOUNTS : detail
    ACCOUNTS ||--o| FIXED_DEPOSITS : detail
    ACCOUNTS ||--o| LOANS : detail
    ACCOUNTS ||--o| CREDIT_CARDS : detail

    PAYMENT_METHOD_ROUTING }o--|| ACCOUNTS : routes_to
```

The practical flow is:

```
member / guest
      │
      ▼
 donation line ──► donation_purpose ──► fund
      │                    │
      │                    └──► budget (optional annual plan)
      ▼
 donation_payment ──► payment_method_routing ──► account
                                                     │
                                                     ▼
                                       journal_entries / journal_lines
```

### How a donation is stored

A donation is intentionally split into two records.

**`donation_payments`** is the money event: who paid, how, when, the total, the reference, and the account that received it. One payment can cover several designations.

**`donations`** is the designation event: one row per purpose and amount, linked to the payment, the donor (member or guest), the fund, and the audit user.

This avoids duplicating payment details across lines and makes reconciliation possible: the sum of donation lines must equal the payment total. The client enforces that during capture; a database-level check is part of the hardening backlog.

### Account model

`accounts` is the spine of the finance module. Every account has a name, code, type, category, opening and current balance, status, and church. Type-specific tables extend it one-to-one:

- `bank_accounts` — bank name, branch, account number, SWIFT
- `savings_accounts` — institution, rate, minimum balance
- `fixed_deposits` — principal, rate, term, maturity date
- `loans` — lender, principal, rate, term, outstanding balance
- `credit_cards` — issuer, limit, due day, outstanding
- `accrued_expenses`, `other_liabilities`
- net asset and equity detail tables

A transfer is designed to write an `account_transfers` header plus two ledger rows (a debit and a credit), then update both `current_balance` values inside one transaction, so a failure at any step rolls the whole thing back. That write path still targets the retired `transactions` table, so transfers are the flow currently waiting on the journal migration described in [Known limitations](#known-limitations-and-hardening-backlog).

### Budgets and actuals

A budget belongs to a donation purpose and carries a year, a budgeted amount, and a date range. The budget page does not store “actual” separately. It asks for donations within the budget's dates and sums them, so actuals cannot drift from the giving ledger. Remaining is computed as budgeted minus actual, and progress is clamped for display.

The trade-off is that a budget's dates are part of its definition; changing them changes history. An explicit budget-period table would be the next refinement.

### Referential integrity trade-off

The schema deliberately uses few foreign keys. This made early iteration fast and kept bulk category tables independent, but it means orphaned rows are possible if application logic is bypassed. The hardening plan is to add foreign keys on the stable core — members, donations, payments, accounts, transfers, journal entries, funds, budgets — after cleaning existing data. The schema already applies a foreign key where it matters most today: budgets reference donation purposes.

---

## API reference

The API is a FastAPI application exposing **80 endpoints** across seven routers. Interactive documentation is available at `/docs` while the server is running. The list below is generated from the routers in `api/routes/`, which are the same files `verify.py` counts.

### Conventions

| | |
|---|---|
| **Base URL** | `http://127.0.0.1:8000` |
| **Content type** | `application/json` |
| **Auth** | `Authorization: Bearer <token>` on every route except login |
| **Routers** | `/auth`, `/member`, `/donation`, `/event`, `/finance`, `/report`, `/settings` |
| **Methods** | Reads are `GET`; creates are `POST`; member/family/event updates are `PUT` |
| **Server responses** | Raw JSON objects, arrays, or scalars |
| **Errors** | FastAPI `{"detail": ...}` with 400/401/422/500 |
| **Client envelope** | `api_request()` normalises everything to `{success, status_code, message, data}` |

The envelope lives on the client so pages never need to know whether a failure was a network error, a 401, or a 500. It also keeps the server idiomatic FastAPI for `/docs` and future web clients.

### Auth — 1 endpoint

| Method | Path | Purpose |
|---|---|---|
| POST | `/auth/login` | Verify credentials, write a login log, return a JWT |

### Members — 12 endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/member/get_members` | Church-scoped member directory |
| GET | `/member/latest_member` | Most recently created member |
| POST | `/member/create_member` | Create a member, optionally with a household |
| POST | `/member/create_household` | Create a member and its household in one transaction; body is the member plus a `household` block (`mode`: `new` / `existing` / `none`, `family_id`, `family_name`, address, `members`) |
| GET | `/member/search_member_suggestor` | Type-ahead suggestions |
| GET | `/member/get_member_data/{member_id}` | Full member profile |
| PUT | `/member/update_member` | Update member details |
| GET | `/member/get_families` | List households |
| POST | `/member/create_family` | Create a household |
| PUT | `/member/update_family_id` | Reassign a member's household |
| GET | `/member/fetch_family_id` | Resolve a household by name |
| GET | `/member/get_family_name/{family_id}` | Resolve a household name by ID |

### Donations and payments — 4 endpoints

| Method | Path | Purpose |
|---|---|---|
| POST | `/donation/create_payment` | Create the payment header; returns `payment_id` |
| POST | `/donation/create_donation` | Create one designation line linked to a payment |
| GET | `/donation/unique_ref_no` | Check card/cheque/online reference uniqueness |
| GET | `/donation/get_connected_account_id` | Legacy deposit-account lookup (queries a table absent from the schema) |

### Events — 5 endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/event/get_events` | List events for the church |
| GET | `/event/get_event/{event_id}` | Event detail |
| POST | `/event/create_event` | Create an event |
| PUT | `/event/update_event` | Update an event |
| DELETE | `/event/delete_event` | Delete an event |

### Reports — 3 endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/report/get_report_filters` | Funds, purposes, methods, categories for the filter bar |
| GET | `/report/get_donation_report` | Giving rows for a date range and filters |
| GET | `/report/get_expense_report` | Expense rows for a date range and filters |

### Settings — 14 endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/settings/get_donation_purpose_list` | Donation purposes |
| GET | `/settings/get_latest_donation_purpose` | Newest purpose |
| POST | `/settings/create_donation_purpose` | Create a purpose, with optional budget |
| DELETE | `/settings/delete_donation_purpose` | Remove a purpose |
| GET | `/settings/get_budget_list` | Budgets joined to purposes and actuals |
| GET | `/settings/get_expense_purpose_list` | Expense purposes |
| GET | `/settings/get_latest_expense_purpose` | Newest expense purpose |
| POST | `/settings/create_expense_purpose` | Create an expense purpose |
| DELETE | `/settings/delete_expense_purpose` | Remove an expense purpose |
| GET | `/settings/get_accounts_list` | Accounts available for routing |
| GET | `/settings/get_account_id` | Resolve an account by name |
| GET | `/settings/get_fund_name` | Resolve a fund name |
| POST | `/settings/save_payment_routing` | Upsert payment-method → account mapping |
| GET | `/settings/get_payment_routing` | Read current routing |

### Finance — 41 endpoints

All paths below are relative to `/finance`. The router is the largest because it covers thirteen account families, their reads and lifecycle, double-entry transfers, funds, fund transfers, and the ledger. It also used to carry 44 category endpoints; those were removed when the category tables were consolidated, which is why the router shrank from the 85 endpoints my CV quotes.

#### Accounts and subtypes — 13 creates

| Method | Path | Account family |
|---|---|---|
| POST | `/create_account` | Generic cash / receivable / payable / header account |
| POST | `/create_bank_account` | Bank |
| POST | `/create_savings_account` | Savings |
| POST | `/create_fixed_deposit` | Fixed deposit |
| POST | `/create_loan` | Loan |
| POST | `/create_credit_card` | Credit card |
| POST | `/create_accrued_expense` | Accrued expense |
| POST | `/create_other_liability` | Other liability |
| POST | `/create_unrestricted_net_asset` | Unrestricted net assets |
| POST | `/create_restricted_net_asset` | Restricted net assets |
| POST | `/create_designated_net_asset` | Designated net assets |
| POST | `/create_retained_earnings` | Retained earnings |
| POST | `/create_other_equity` | Other equity |

#### Account reads and lifecycle — 19 endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/get_all_accounts` | All accounts with balances |
| GET | `/get_latest_account` | Most recently created account |
| GET | `/get_account_data` | Account detail |
| GET | `/get_account_balance` | Balance by account name |
| GET | `/get_all_fixed_deposits` | Fixed-deposit list |
| GET | `/get_latest_fixed_deposit` | Newest fixed deposit |
| GET | `/get_fixed_deposit_name` | Resolve a fixed deposit |
| GET | `/get_credit_cards` | Credit-card accounts |
| GET | `/get_accrued_expenses` | Accrued expenses |
| GET | `/get_other_liabilities` | Other liabilities |
| GET | `/get_unrestricted_net_assets` | Unrestricted net assets |
| GET | `/get_restricted_net_assets` | Restricted net assets |
| GET | `/get_designated_net_assets` | Designated net assets |
| GET | `/get_retained_earnings` | Retained earnings |
| GET | `/get_other_equity` | Other equity |
| GET | `/list_bank_accounts_for_linking` | Banks usable by savings/FD |
| GET | `/list_all_linkable_accounts` | All linkable accounts |
| POST | `/update_account_status` | Activate / deactivate |
| POST | `/delete_account` | Remove an account |

#### Transfers, ledger, and funds — 9 endpoints

| Method | Path | Purpose |
|---|---|---|
| POST | `/create_account_transfer` | Double-entry transfer with balance check |
| GET | `/get_transfer_no` | Next transfer reference |
| GET | `/list_transfer_accounts` | Accounts eligible for transfer |
| GET | `/get_transactions` | Legacy ledger read; still queries the retired `transactions` table |
| POST | `/create_fund` | Create a fund |
| GET | `/get_all_funds` | List funds |
| GET | `/get_latest_fund` | Newest fund |
| POST | `/create_fund_transfer` | Move money between funds |
| GET | `/get_all_fund_transfers` | Fund transfer history |

The 18 income-category and 26 expense-category endpoints that appeared here in the
53-table revision no longer exist. Categories are rows in `expenses` and
`expense_purposes` now, so one create and one read endpoint per category became
unnecessary. [What changed since the CV](#why-the-category-tables-were-removed)
explains the reversal; the tagged `cv-2026-11-06` revision still shows the old routes.

### Endpoint count at a glance

| Router | Endpoints |
|---|---:|
| `/finance` | 41 |
| `/settings` | 14 |
| `/member` | 12 |
| `/event` | 5 |
| `/donation` | 4 |
| `/report` | 3 |
| `/auth` | 1 |
| **Total** | **80** |

`python verify.py --check` re-derives this table from `api/routes/` and fails if any row
drifts, so the table cannot quietly go stale.

---

## Engineering decisions

These are the choices that shaped the system, with the reasoning and the cost of each. A decision without a trade-off is just a preference.

### 1. Desktop client, not a browser app

**Decision:** build the primary experience in PySide6 rather than React or server-rendered templates.

**Why:** church administration is high-volume keyboard work on a trusted office machine. A native client gives immediate table rendering, native dialogs, responsive search, and offline-tolerant window management without a front-end build pipeline. It also let one developer own the entire product.

**Trade-off:** distribution is heavier (an installer or one-file executable), there is no zero-install access, and every deployment is a client update. A future web client is possible because the API is already a separate tier; the current choice optimises for the user in the office, not for reach.

### 2. FastAPI as a separate process

**Decision:** the UI does not import database code; it talks HTTP to a FastAPI service.

**Why:** a clean seam. The API can be hosted on the church server, backed up independently, documented with OpenAPI, and tested without launching Qt. Credentials and the database never ship to the workstation.

**Trade-off:** two processes to run during development, and a hard-coded local base URL until configuration is added. The seam is worth it: it turns a desktop program into a real client/server system.

### 3. PostgreSQL over SQLite

**Decision:** use PostgreSQL from the start.

**Why:** concurrent staff, decimal money, real date semantics, transactional integrity, and a path to remote hosting. SQLite would have simplified development but would have made the first multi-user deployment a rewrite.

**Trade-off:** a database service to install and administer. The setup guide treats that as an explicit prerequisite rather than hiding it.

### 4. One payment, many donation lines

**Decision:** separate `donation_payments` from `donations`.

**Why:** a single cheque can cover tithe, missions, and building fund. Storing the cheque three times invites inconsistency; storing it once and pointing three designations at it keeps the money event atomic.

**Trade-off:** two writes in sequence from the client. If the second write fails, a payment can exist without lines. The mitigation today is a warning that reports failed lines; the durable fix is a single server-side transaction endpoint.

### 5. JWT with a one-hour lifetime and in-memory storage

**Decision:** stateless HS256 tokens, kept only in the client process.

**Why:** simple, no server session store, and a clear expiry boundary. In-memory storage means a stolen disk image does not contain a valid token.

**Trade-off:** staff log in again after the token expires or the app restarts. A refresh-token design would improve that, at the cost of secure storage and revocation.

### 6. `ch_id` from the token, not the request

**Decision:** tenant identity is derived from the authenticated session.

**Why:** it removes an entire class of cross-tenant access bugs. The client cannot widen its scope by editing a payload.

**Trade-off:** every database function must accept and apply `ch_id`; a missed filter is a silent leak. Code review and a repository-level lint/test for scoped queries are the next controls.

### 7. UUID-free, human-readable schema

**Decision:** integer surrogate keys and descriptive table names.

**Why:** easier reporting, easier debugging, readable SQL, and simpler exports. Church data is not publicly addressable, so opaque identifiers buy little.

**Trade-off:** IDs are guessable if an endpoint is ever exposed without scoping; the tenant rule above is the real defence.

### 8. Application-enforced integrity

**Decision:** most relationships are logical, not foreign keys.

**Why:** fast iteration across a schema that churned heavily in its first weeks. It also avoided migration ordering problems while tables were still being added and removed.

**Trade-off:** orphans and inconsistent deletes are possible. This is the most important schema debt; the remediation is staged in the backlog.

### 9. Categories as data — a decision I reversed, and why

**Decision (current):** one `expenses` table with a `category` column, plus an
`expense_purposes` list for configurable naming. Income is recorded through the
journal line against the chart of accounts. A category is a row, not a table.

**The earlier decision, and why it was wrong.** The 53-table revision my CV references
gave every income and expense category its own table — thirteen `expense_*` tables and
nine `income_*` tables — on the argument that each category needs its own fields. In
practice the fields were identical: amount, date, account, description, audit columns.
Twenty-two tables encoded one fact twenty-two times, and every report had to `UNION ALL`
across them. Adding a category meant a schema migration, the data layer changed in twenty-two
places, and 44 of the 123 endpoints were the same create/read pair with a different
table name. I removed all 22 tables and their 44 endpoints on 2026-11-29.

**Why document a reversal instead of quietly fixing it?** Because the CV quotes the old
numbers. A reviewer deserves the reasoning and the diff, not a repository that has been
edited to match a document. The tagged revision holds the old design; this one holds the
replacement; [What changed since the CV](#what-changed-since-the-cv) lists every table
and endpoint that moved between them.

**Trade-off of the new model:** category-specific validation now lives in application
code and a `CHECK`-able list rather than the table's columns, so genuinely divergent
records (a loan with a rate, a deposit with a maturity date) still need their own table.
That is why accounts kept their subtype tables — bank, savings, fixed deposits, loans,
credit cards, accrued expenses, other liabilities, and the equity families — while
expenses did not.

### 10. Report generation on the client

**Decision:** the server returns rows; the client composes the PDF, workbook, and CSV.

**Why:** the report design controls (logo, accent, layout, columns) are interactive and need instant preview. Generating locally avoids shipping a headless renderer and keeps the server stateless.

**Trade-off:** exports depend on the client environment, and very large reports would be limited by desktop memory. The API already paginates nothing, so the next step is server-side streaming for large ranges.

### 11. Explicit, readable UI code over a component framework

**Decision:** build widgets directly with Qt layouts and inline QSS.

**Why:** total control over spacing, typography, and motion; no abstraction tax; and one dependency instead of a design-system package.

**Trade-off:** large files (the report page is 3,266 lines) and repeated style strings. Shared widgets and a QSS module exist, but the next refactor should extract more of the repeated card, button, and table patterns.

---

## Design system and UI engineering

The interface is intentionally warm rather than corporate. Church software is used for weddings, funerals, giving, and membership; it should not feel like a tax portal.

### Palette

| Token | Hex | Use |
|---|---|---|
| Gold | `#E8B923` | Primary accent, active states, key actions |
| Sand | `#D4A574` | Secondary accent, charts, highlights |
| Espresso | `#3C2F2F` | Primary text, sidebar |
| Taupe | `#6B5B5B` | Secondary text |
| Paper | `#FDFBF7` | Page background |
| Linen | `#F5EDE4` | Cards, panels |
| Stone | `#F0E8DD` | Dividers, subtle fills |

### Typography and surfaces

- DejaVu Sans as the portable UI face, with a serif display treatment for brand and report titles.
- Rounded cards (12–16 px), 1 px warm borders, and low-contrast shadows instead of heavy chrome.
- Consistent 8 px spacing rhythm and 38–44 px control heights for comfortable touch and mouse use.
- Section labels in small caps with letter spacing, so long forms remain scannable.

### Interaction details

- **Animated accordion sidebar** using `QPropertyAnimation` and eased curves; finance children expand without a jarring layout jump.
- **Search with `QCompleter`** for donors and members, including keyboard-first selection.
- **Empty states** that say what is missing and what to do next, rather than showing a blank table.
- **Retry banners** on failed loads, with the error message kept short and the technical detail available.
- **Confirmation dialogs** for destructive actions, using a shared `DialogWindow` base for consistent framing.
- **Currency and date formatting** at the presentation edge, with the database left in canonical form.

The visual system is implemented with inline QSS and shared helper widgets. It is not a component library, but the repeated primitives (cards, pills, stat tiles, field rows) are consistent enough that pages feel like one product.

---

## Error handling and observability

### Server side

Three exception handlers sit at the application boundary:

| Exception | Response | Logged |
|---|---|---|
| `HTTPException` | Same status code and detail | Yes |
| `KeyError` | `400` — “Missing required field” | Yes, with traceback |
| Any other `Exception` | `500` — “Internal server error” | Yes, with traceback |

Each entry in `application_logs` records the HTTP method, URL, client IP, authenticated user and church when a token is present, the error type and message, and the traceback. The token is decoded for context without being trusted for authorization; a malformed token simply yields no user context.

This gives a single place to answer “what broke, for whom, and when?” without a third-party APM. It is deliberately lightweight; structured JSON logs, request IDs, and metrics are future work.

### Client side

`api_request()` converts transport failures, non-2xx responses, and malformed payloads into one predictable shape. Pages then:

- show an inline error banner for list-loading failures,
- show a dialog for actions the user explicitly triggered,
- keep the previous data visible instead of blanking the screen,
- and disable actions that cannot succeed (for example, export before a report is generated).

Validation happens twice: the dialog gives immediate feedback, and the server re-validates because the client is never trusted.

---

## The reporting and export pipeline

Reporting is where the database, the API, and the UI meet, so it is worth tracing end to end.

### 1. Filter discovery

On open, the report page calls `/report/get_report_filters`. The server returns the funds, donation purposes, payment methods, expense categories, and expense purposes available to that church. The page populates its combos from live data, not hard-coded lists.

### 2. Parameter collection

`collect_report_params()` turns the UI state into a request:

```json
{
  "from_date": "2026-01-01",
  "to_date": "2026-12-31",
  "fund_id": 2,
  "purpose_category": "Missions",
  "payment_method": "Card",
  "donor_type": "Member"
}
```

Only active filters are sent. Giving and expense reports share the date range but have different optional fields.

### 3. Server query

The giving report joins donation lines to payments, purposes, funds, and members. The expense report reads the expense records for the range. Both are church-scoped and ordered for presentation. The response includes the rows needed for both the table and the summary, so the client does not re-query for KPIs.

### 4. Client presentation

The page computes the KPI strip from the returned rows:

- **Giving:** entries, total giving, average gift, unique donors.
- **Expenses:** entries, total spend, average entry, top category.

Results can be viewed as a table or as a paginated document. Grouping, sorting, density, and column visibility are view concerns and do not change the underlying data.

### 5. Export

| Format | Library | What is produced |
|---|---|---|
| PDF | ReportLab | Cover block, summary, breakdown, detail table, footer, chosen accent and logo |
| XLSX | openpyxl | Typed cells, headers, number formats, summary sheet |
| CSV | stdlib `csv` | Flat rows for further analysis |

Files are written to `exports/` with a timestamped, human-readable name. The PDF is composed from primitives rather than a bitmap, so it stays sharp at print size and the layout can adapt to column choices.

### 6. Saved setup

The report configuration is stored with `QSettings`, keyed to the report type. Reopening the page restores the last date range, filters, grouping, and design choices. This is a small feature with outsized effect on daily use.

---

## Running Vera locally

The source is private, so these instructions assume you have been granted access to the repository. They describe the development setup used while building the application.

### 1. Prerequisites

| Requirement | Version / notes |
|---|---|
| Python | 3.10 or newer (3.11/3.12 recommended) |
| PostgreSQL | 14 or newer, running locally or reachable over the network |
| Git | Any recent version |
| OS | Windows 10/11, macOS, or a Linux desktop with Qt support |

Qt ships with PySide6 as a wheel, so no separate Qt installation is required. On a bare Linux machine you may still need the usual X11/Wayland libraries for Qt.

### 2. Create the environment

```bash
cd Vera
python -m venv .venv
```

Activate it:

```bash
# Windows (Git Bash)
source .venv/Scripts/activate

# macOS / Linux
source .venv/bin/activate
```

### 3. Install dependencies

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

The requirements file pins the full stack: FastAPI, Uvicorn, PySide6, psycopg 3 (with the binary wheel), PyJWT, python-jose, bcrypt, ReportLab, pandas, openpyxl, python-dotenv, requests, and PyInstaller.

> If psycopg complains about a missing libpq at import time, install the binary extra: `pip install "psycopg[binary]"`. The pinned requirements already include the binary package on supported platforms.

### 4. Create the database

```bash
psql -U postgres -c "CREATE DATABASE vera_cms;"
```

Use any database name; it must match `DB_NAME` in the next step.

### 5. Configure the server environment

Create `src/server/.env`:

```dotenv
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=vera_cms
DB_USER=postgres
DB_PASSWORD=your-database-password

# HS256 signing key — use a long random value, never commit it
JWT_SECRET=replace-with-at-least-32-random-characters
```

Notes:

- The private build currently reads the signing key under a legacy variable name. Set the value under the exact name found in `src/server/security/token_gen.py`; `JWT_SECRET` is the intended name once the rename lands. The value and handling are the same.
- `.env` is git-ignored. Do not commit it, and do not reuse a production database password for development.

### 6. Initialise the schema

From the project root, with the virtual environment active:

```bash
python -c "from src.server.database.database import init_db; init_db()"
```

**This is destructive.** `init_db()` drops and recreates the `public` schema, applies `schema.sql`, and seeds two demonstration churches with administrative users. Never run it against a database that contains real records.

The seed creates two demonstration churches and two users; their development credentials are defined in the seed script. Change those passwords before using the system with real data, and do not reuse the credentials anywhere else.

#### Optional: the demonstration dataset

The `init_db()` seed creates the churches and their logins and nothing else, so every page opens on an empty state. `sql/demo_seed.sql` in this repository adds one invented church on top of an empty schema: six members with one household of three, a chart of accounts, three funds, four donation purposes, three expense purposes, payment routing, two budgets, four payments with six designation lines, two expenses, an account transfer with both ledger legs, a fund transfer, and two events.

```bash
psql -U postgres -d vera_cms -f sql/demo_seed.sql
```

```
Email:    admin@st-alder.example
Password: Demo1234!
```

The script refuses to run twice: if the demo church is already present it raises and rolls back, so it cannot double the data. Every name is invented, every email uses the reserved `.example` domain, and the bank details are placeholders. Account balances are the reconciled figures for the ledger rows in the same file — the arithmetic is written out at the end of the script so it can be checked by hand. It is not a full accounting close, and it does not simulate months of history.

One caveat, stated because the numbers above should be checkable: the seed's ledger block
still inserts into the retired `transactions` table, because the transfer and ledger code
it mirrors has not been ported to `journal_entries` / `journal_lines` yet. That block
fails against the published schema until the journal migration described in the backlog
lands; everything before it loads normally.

### 7. Start the API

```bash
uvicorn src.server.main:app --host 127.0.0.1 --port 8000 --reload
```

Check that it is alive:

- `http://127.0.0.1:8000/docs` — interactive OpenAPI documentation
- `http://127.0.0.1:8000/redoc` — reference view

If port 8000 is busy, choose another port and update `BASE_URL` in `src/client/api/api_config.py`.

### 8. Start the desktop client

In a second terminal, with the environment active:

```bash
python -m src.client.main
```

Use `-m` from the project root. Running the file directly can break the `src.client...` imports depending on the working directory.

Log in with one of the seeded accounts, then change its password before entering any real data.

### 9. Optional: build a standalone executable

The client is PyInstaller-aware: `resource_path()` resolves assets from `sys._MEIPASS` when frozen and from the project directory when run from source.

```bash
pyinstaller --noconfirm --onefile --windowed \
  --name Vera \
  --icon assets/windowIcon.ico \
  --add-data "assets;assets" \
  src/client/main.py
```

On macOS/Linux, the `--add-data` separator is `:` instead of `;`. The executable still needs a reachable API and a configured database; it is a client, not an all-in-one server.

### 10. Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `Connection refused` on login | API not running, or wrong port | Start Uvicorn; confirm `BASE_URL` |
| `401 Unauthorized` immediately | Token expired or server clock skewed | Log in again; check system time |
| `password authentication failed` | Wrong `DB_*` values | Recheck `.env`; test with `psql` |
| `relation ... does not exist` | Schema not initialised | Run `init_db()` on an empty database |
| Blank window / missing logo | Assets not found | Run from the project root, or include `assets` in the build |
| `could not load platform plugin` (Linux) | Missing Qt system libraries | Install the distro's Qt/X11 runtime packages |
| Report export fails | `exports/` not writable | Create the folder or fix permissions |

### 11. Operational notes

- The API and database can run on different machines; only `BASE_URL` and the server `.env` change.
- Back up the PostgreSQL database, not the client installation.
- Logs live in `application_logs` and `login_logs`; there is no log rotation yet.
- The client writes exports locally, so reports are only as portable as the workstation.

---

## A ten-minute review path

If you are reviewing Vera for a role or an investment, this is the shortest route to a fair judgement.

0. **If you have my CV, read [What changed since the CV](#what-changed-since-the-cv) first** (2 minutes). It explains why the numbers here differ from the ones on the CV, and the tag that preserves the version the CV describes.
1. **Read [The problem](#the-problem-vera-solves) and the design principles** (2 minutes). Decide whether the product thesis is coherent.
2. **Look at the four screenshots** (2 minutes). The members directory, donation capture, finance workspace, and budgets page show the visual and interaction standard.
3. **Read [Architecture](#architecture) and the request lifecycle** (2 minutes). Confirm the client/server/database separation and the authentication path.
4. **Skim [Data model](#data-model)** (2 minutes). Look at the payment/line split, the account subtypes, and the budget actuals rule.
5. **Scan the [API inventory](#api-reference)** (1 minute). Note the breadth and the consistency of the routers.
6. **Read [Engineering decisions](#engineering-decisions) and [Known limitations](#known-limitations-and-hardening-backlog)** (2 minutes). The trade-offs and the self-audit are the most useful signal of engineering maturity.

Then ask for a live walkthrough of donation capture, the finance workspace, and the report path. That flow exercises authentication, tenancy, validation, transactions, aggregation, and export — with the routing gap and its fix plan discussed openly.

---

## Testing and quality

Vera has **no automated test suite, no CI pipeline, and no linter configuration** at this stage. That is a real limitation, not a footnote to bury. The backend logic — especially transfers, donation/payment consistency, and report totals — is exactly the kind of code that should have unit and integration coverage before production use.

What exists today is a disciplined manual smoke path:

| Area | Check | Expected result |
|---|---|---|
| Auth | Log in with valid and invalid credentials | Valid opens the shell and is logged; invalid shows a clear error |
| Tenancy | Inspect API calls for `ch_id` | Church comes from the token, never the payload |
| Members | Create a member with a new family | Member and family persist; directory refreshes |
| Members | Search by partial name and email | Matching rows and suggestions appear; count is correct |
| Donations | Split one payment across three purposes | **Blocked today** by the routing lookup; after the fix: one payment, three lines, matching total |
| Payments | Reuse an existing card reference | Validation blocks the duplicate |
| Payments | Cash tender below total | Change calculation rejects the payment |
| Routing | Pay by card | **Blocked today**; after reconciliation: the configured card account receives the deposit |
| Finance | Transfer more than the source balance | Transfer is rejected; balances unchanged |
| Finance | Transfer a valid amount | Two ledger rows; both balances updated |
| Budgets | Record a donation inside the budget period | Actual and remaining update on refresh |
| Reports | Generate giving for a date range | KPIs and rows agree with the ledger |
| Reports | Export PDF, XLSX, CSV | Files open, totals match the preview |
| Errors | Stop the API and load a page | Inline error with a retry path, no crash |

The intended next step is a pytest suite over the database modules with a disposable PostgreSQL schema, plus API tests through `TestClient`. The destructive `init_db()` makes a dedicated test database essential.

---

## Implementation status

Vera is an actively developed product, not a finished commercial release. The table below separates what is genuinely end to end from what is still a shell.

| Area | Status | Detail |
|---|---|---|
| Login and session | **Complete** | JWT issue/verify, bcrypt, success audit, in-memory client session |
| Member directory | **Complete** | List, search, suggest, profile, create, edit |
| Households | **Complete** | Create, assign, resolve, inline creation during member onboarding |
| Donation capture | **UI and API complete; commit blocked** | Member/guest, multi-line, purposes, funds, totals; final write waits on routing reconciliation |
| Payment capture | **UI and API complete; commit blocked** | Four methods, validation, reference uniqueness; deposit lookup reads a legacy table |
| Recent donations list | **Preview only** | Local sample rows, explicitly labelled; no list endpoint yet |
| Expense capture | **UI complete, persistence pending** | Form and validation exist; create endpoint not wired |
| Accounts | **Complete** | 13 families, subtype forms, list, detail, status |
| Chart of accounts | **Complete** | Category-grouped read view |
| Transfers | **UI complete, write path mid-migration** | Balance check and double entry; inserts still target the retired `transactions` table |
| Journal | **Schema and UI built; data source migrating** | Entry/line tables with double-entry constraints; page still reads `/finance/get_transactions` |
| Funds | **Mostly complete** | Create/read solid; fund transfers persist to `fund_transfers` but do not yet adjust balances |
| Budgets | **Complete** | Budget creation via purpose; actuals from donations |
| Events | **Complete for list/create/detail** | Update and delete exist on the API |
| Giving reports | **Complete** | Filters, KPIs, table/document views, exports |
| Expense reports | **Complete** | Filters, KPIs, table/document views, exports |
| Settings lists | **Complete** | Donation and expense purposes, budgets |
| Payment routing | **Partially wired** | Settings writes `payment_method_routing`; the donation path still reads `settings_finance` |
| General settings | **Placeholder** | Honest empty state |
| Dashboard | **Layout only** | Tiles await an aggregation endpoint |
| Email receipts | **Legacy, not wired** | Existing module needs review and a provider decision |
| Role-based access | **Not implemented** | Role claim present; no route enforcement |
| Automated tests | **None** | Manual smoke path documented above |
| Migrations | **None** | `init_db()` is destructive |

---

## Known limitations and hardening backlog

The following is a self-audit. Each item is a deliberate, tracked gap rather than an unknown.

**Highest-priority correctness fixes.** Two flows are between revisions right now, and both are scheduled for the next milestone:

1. **Payment routing has two sources of truth.** Settings persists to `payment_method_routing`, but `donation_db.get_connected_account_id()` queries a legacy `settings_finance` table that `schema.sql` does not create. Until those are reconciled, the payment dialog cannot resolve an account and the donation commit fails.
2. **The journal migration is half done.** `journal_entries` and `journal_lines` exist and are indexed, but `create_account_transfer` and `get_all_transactions` in `finance_db.py` still read and write the retired `transactions` table, so account transfers fail until those call sites are ported. No journal endpoints are exposed yet.

### Security and correctness

1. **No route-level authorization.** Any authenticated user can call any endpoint. Add role checks (`admin`, `finance`, `viewer`) and a permission matrix.
2. **A few legacy reads are not church-scoped.** Functions that fetch by primary key alone should also filter on `ch_id`; add a repository-level test that fails when a query lacks it.
3. **No foreign keys on most relationships.** Add them to the stable core after cleaning data, then replace application-only integrity.
4. **No CSRF/CORS hardening.** Not urgent for a desktop client, but required before a browser client or public API.
5. **Signing-key variable rename.** The private build still uses a legacy name; standardise on `JWT_SECRET`.
6. **Development seed accounts.** They must be removed or forced to reset before any shared deployment.
7. **Hard-coded SMTP values in the legacy receipt module.** Move to environment configuration or delete the module until it is rebuilt.

### Architecture and operations

8. **Ad-hoc dict payloads.** Most routes accept raw dictionaries instead of Pydantic request/response models, so validation is manual. The member router now has shared validators plus Pydantic models for `/member/create_household` (`src/server/validation.py`), and its 422 responses list the offending field. Roll the same pattern out to the other routers to get typed validation, generated OpenAPI contracts, and better error messages everywhere.
9. **No migrations.** Introduce Alembic (or a versioned SQL runner) before the schema changes again in a deployed environment.
10. **Destructive initialisation.** Separate “create schema” from “reset demo data”; require an explicit flag for the latter.
11. **Connection per request.** Add a connection pool (psycopg_pool) and measure before claiming an improvement.
12. **No pagination.** Lists load everything; add cursor or limit/offset pagination for members, donations, and the ledger.
13. **Hard-coded localhost.** Read the API base URL from configuration and support HTTPS.
14. **No request IDs or structured logs.** Add a request ID to responses and application logs; consider JSON logs.
15. **No backups or retention policy.** Document a PostgreSQL backup routine and log retention.

### Product completeness

16. **Dashboard aggregation.** Implement the metrics endpoint and replace the zero placeholders.
17. **Donation list feed.** Add a paginated recent-donations endpoint and remove the preview label.
18. **Expense persistence.** Add the create/list expense endpoints and connect the existing form.
19. **Fund-transfer balances.** `fund_transfers` now exists and records movement, but fund balances are still derived from donations only. Recalculate balances from giving plus transfers in one query so the two cannot disagree.
20. **Income recording.** With the category tables gone, non-gift income still has no capture surface. It needs one entry point that writes a journal entry against the chart of accounts.
21. **Email receipts.** Rebuild on a transactional email provider with PDF attachment, retries, and delivery logs.
22. **Large-report streaming.** Move very large exports server-side or stream rows to the client.

---

## Roadmap

### Next (make the promise true)

- **Reconcile payment routing to a single table** and unblock the donation commit. This is the one defect that stops the flagship flow from completing.
- **Finish the journal migration:** port the account-transfer writes and the ledger read off the retired `transactions` table, expose journal reads, and delete the leftover `/finance/get_transactions` route.
- **Dashboard metrics** from real aggregates, replacing the eight zero tiles.
- **Recent donations endpoint**, so the labelled preview list becomes a real feed.
- **Expense create/list endpoints** and a persisted expense ledger — the form is finished and waiting for them.
- **Fund balances from giving plus transfers**, now that `fund_transfers` exists.
- **Role-based authorization** on every router, using the `role` claim already in the token.
- **Alembic migrations and a non-destructive seed command**, so the schema can change in a deployed environment.

Recently completed, and therefore no longer on this list: the 22 category tables and their 44
endpoints, the missing `fund_transfers` table, and the replacement of the flat `transactions`
ledger by `journal_entries` / `journal_lines`.

### Then (make it dependable)

- pytest coverage for database modules and API routes; a disposable test database in CI.
- Connection pooling and pagination.
- Foreign keys on the core tables and a data-cleanup script.
- Configurable API URL, HTTPS, and token refresh.
- Structured logging with request IDs and a simple admin log view.

### Later (make it a product)

- Email/PDF donor receipts with delivery tracking.
- Pledge tracking and contribution statements.
- Event attendance and volunteer scheduling.
- Multi-user roles and approval workflows for expenses.
- Optional web portal for members, reusing the existing API.
- Backup/restore tooling and an installer with auto-update.

---

## What this project demonstrates

| Skill | Evidence in Vera |
|---|---|
| **Product thinking** | A coherent thesis, explicit non-goals, labelled preview data, honest empty states, and a roadmap grounded in real gaps |
| **Backend engineering** | 80 endpoints, layered routers, dependency-injected auth, shared validators and Pydantic request models, global error handling |
| **Database design** | 33-table schema, decimal money, account subtypes, double-entry journal with database-enforced rules, church-scoped rows, audit columns |
| **Engineering judgement** | Built 22 category tables and 44 endpoints, then removed them when the design proved wrong — and documented the reversal instead of editing the repository to match an outdated CV |
| **Desktop UI engineering** | 36,000+ lines of PySide6, custom design system, animated navigation, searchable dialogs, responsive layouts |
| **Financial domain modelling** | Payments vs designations, chart of accounts, funds, budgets with derived actuals, transfer rollback |
| **Security awareness** | Bcrypt, HS256 with expiry, bearer auth, in-memory tokens, audit logs, explicit tenant boundary — and a candid list of what is missing |
| **Reporting and export** | Server-side aggregation, interactive preview, designed PDF, typed Excel, CSV, saved report setups |
| **Delivery** | PyInstaller packaging, `_MEIPASS` asset handling, environment configuration, setup documentation |
| **Code communication** | This report, architecture diagram, README, and a self-audit that does not hide the unfinished parts |

---

## Source access

Vera's full source is private because it contains a complete backend, deployment configuration, and real church workflows. This repository publishes the database DDL, the seven API routers, the token module and a reconciliation query, so the schema and the endpoint count can be verified here rather than taken on trust ([Verify the numbers](#verify-the-numbers)). What stays private is the SQL and business layer in `src/server/database/` and the PySide6 client.

Available on request:

- a guided walkthrough of donation capture, the finance workspace, and reporting;
- an architecture and schema deep dive;
- sanitised code samples from the data layer and report engine;
- a live demo using demonstration data.

Please use the contact details on the repository owner's profile, or open an issue here.

---

## Glossary

| Term | Meaning in Vera |
|---|---|
| **Church** | The tenant boundary. Every business row carries `ch_id`. |
| **Member** | A person in the directory, optionally belonging to a household. |
| **Family** | A household record that groups members. |
| **Donation** | One designation line: amount + purpose + optional fund, linked to a payment. |
| **Payment** | The money event: donor, method, total, reference, deposit account. |
| **Purpose** | The designation of a gift (e.g. Tithe, Missions) or a category for expenses. |
| **Fund** | A bucket of money with its own balance and reporting identity. |
| **Account** | A line in the chart of accounts; may have subtype detail (bank, loan, card…). |
| **Transfer** | A double-entry movement between two accounts, producing a debit and a credit. |
| **Budget** | An annual plan attached to a donation purpose, with actuals derived from giving. |
| **Routing** | The configured mapping from payment method to deposit account. |
| **JWT** | The signed token that carries user, church, role, and expiry claims. |
| **Tenant scoping** | Restricting every query to the authenticated user's church. |

---

*Vera is designed, built, and documented by its author as a solo product engineering project. Screenshots contain demonstration data only.*

