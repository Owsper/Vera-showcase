# Security policy

## What this repository is

This is a **public showcase**, not a deployed service. It contains a snapshot of the
database DDL, the HTTP routers and the token module from a larger private application.
Nothing here runs on its own: the routers import a database layer that is not published,
and there is no server, no database and no secret in this repository.

That shapes what a vulnerability report can even mean here, so the scope below is
deliberate rather than a formality.

## Reporting a vulnerability

**Please do not open a public issue for a security problem.**

Use GitHub's private reporting instead: go to the **Security** tab of this repository and
choose **Report a vulnerability**. That opens a private advisory visible only to me.

Useful in a report:

- What the issue is and which file it affects (`db/schema.sql`, `api/routes/…`,
  `api/security/…`, `sql/…`).
- Why it matters, and what an attacker could do with it.
- A minimal reproduction: the request, the SQL, or the sequence of steps.
- Whether you believe it also affects the private application, since a fix belongs there
  first.

I will acknowledge a report within a few days and tell you what I intend to do. This is a
solo project, so please read that as an honest estimate rather than an SLA.

## In scope

- **Tenant isolation.** Anything that would let a caller read or write another church's
  rows. The design rule is that `ch_id` comes from the verified token and never from the
  request body; a route that violates it is a real finding.
- **Token handling.** Weaknesses in `api/security/token_gen.py` or
  `token_verifier.py`: signature verification, expiry checking, algorithm confusion,
  claim handling.
- **Authentication.** The login route's password check, the user lookup, or the login
  audit record.
- **Schema-level data integrity.** Constraints that permit a state the application
  assumes is impossible — for example a payment whose donation lines do not sum to its
  total, or negative money.
- **Accidentally committed secrets.** Credentials, keys, tokens or personal data found
  anywhere in this repository or its history.

## Out of scope

These are **known and documented**, not oversights. Reporting them is welcome but they
are already tracked in the README's
[hardening backlog](README.md#known-limitations-and-hardening-backlog):

- Route-level authorization. Every authenticated user can call every endpoint; the
  `role` claim exists but is not enforced. Authentication is not authorization.
- The `role` claim being advisory, and the absence of refresh tokens.
- The deliberate scarcity of foreign keys, and the orphan rows that implies if the
  application layer is bypassed.
- The demo password in `sql/demo_seed.sql`. It is a published fixture for invented data
  and is meant to be changed by anyone who runs it.
- Anything that requires the private application source to demonstrate, because a
  reviewer cannot see it here.

One thing worth stating plainly rather than leaving to a report: an early development
credential was once hard-coded in the private application. It has been masked in the
current code and treated as compromised — masking does not revoke anything, so it is
revoked at the provider. If you find any live credential anywhere in this repository or
its history, that is the most valuable thing you can report.

## Supported versions

There are no releases. The only supported revision is the current `main`. The tag
`cv-2026-11-06` exists to preserve the state quoted in my CV; it is history, not a
supported version, and it will not receive fixes.

## What I do not offer

No warranty, no support commitment and no guarantee of a fix on any timeline. This is a
portfolio project under active development, and the honest framing is that it is not a
hardened multi-tenant system yet — see the backlog for the short version of why.
