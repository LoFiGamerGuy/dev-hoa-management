# HOA Management Platform

An auditable suite of AI virtual agents for community-association management — resident service,
bookkeeping, vendor dispatch, and board meetings — built as a tenant-isolated cloud SaaS with every
money-, vote-, and legal-interpretation event on an append-only, rebuildable ledger.

> **This README is navigation + the single home of the precedence order. It is not design
> authority** (except that the precedence list below is authoritative and lives *only* here).

---

## Reading order (start here)

1. **`CLAUDE.md`** — session constitution: what to read before any work + the hard invariants.
2. **`Docs/PROJECT_OPERATING_MODEL.md`** — how work is decided, scoped, built, verified, recorded.
3. **`AGENTS.md`** — the independent reviewer's doctrine (incl. the cross-family mandate).
4. **Design canon:** `Docs/ARCHITECTURE.md` → `Docs/DATA_MODEL.md` → `Docs/DOMAIN_SPEC.md`.
5. **Constraints:** `Docs/COMPLIANCE_BOUNDARIES.md`, `Docs/SECURITY_AND_PRIVACY.md`.
6. **Planning:** `Docs/IMPLEMENTATION_BACKLOG.md`, `Docs/DOCUMENT_MANIFEST.md`,
   `Docs/AGENT_OPERATIONS.md`.
7. **Work:** the ACTIVE packet in `Tasks/`, decisions in `DECISION_LOG.md`, ADRs in `ADRs/`.

---

## Authority / precedence order (authoritative — single home)

When two sources conflict, the higher-ranked wins **and the conflict is reported, never silently
resolved.** No other document may assert its own rank.

1. **Explicit rulings by the human owner** (recorded in `DECISION_LOG.md`).
2. **`DECISION_LOG.md`**, then the constraint docs (`COMPLIANCE_BOUNDARIES.md`,
   `SECURITY_AND_PRIVACY.md`).
3. **The ACTIVE task packet** — scope/authorizations/acceptance of the current task only.
4. **Workflow policy** (`Docs/PROJECT_OPERATING_MODEL.md`, `Docs/AGENT_OPERATIONS.md`, `AGENTS.md`).
5. **Design / architecture canon** (`ARCHITECTURE.md`, `DATA_MODEL.md`, `DOMAIN_SPEC.md`).
6. **Implementation backlog / milestone definition** (`Docs/IMPLEMENTATION_BACKLOG.md`).
7. **Living operational records** (`Docs/ops/*`).
8. **This README** — navigation only (except this precedence list).
9. **Archive** — historical reference only.

**External-source rule:** first-party docs + verified observed tool behavior outrank third-party
sources; verified behavior outranks docs where they conflict (log the discrepancy). For
legal/regulatory content, primary source text outranks any summary, and agents cite the governing
section for any legal/fee conclusion.

---

## Project shape (at a glance)

- **Stack:** TypeScript (strict) event-sourced core + API + web; Python AI/agent layer; Postgres
  (multi-tenant, RLS). See `ADR-0001`, `ADR-0002`.
- **Core idea:** append-only events are truth; all read models are rebuildable projections; agents
  read via a typed seam and write only via validated commands→events.
- **Four agents:** Virtual Manager, Accountant + Payables, Vendor Locator + Dispatch, Meeting
  Manager. See `Docs/DOMAIN_SPEC.md`.
- **Governance:** spec → build → same-family review → **cross-family review** → fix → **human
  merge**. One task packet ACTIVE at a time. Tool-reported success is not success.

## Status

M0 (Foundation) in progress. First packet: `Tasks/TASK-M0-001.md` (restorable baseline). Nothing
past M1 is built until the M1 acceptance criteria in `Docs/IMPLEMENTATION_BACKLOG.md` are verified
and accepted.

## Repository

`https://github.com/LoFiGamerGuy/dev-hoa-management` — human owner holds sole merge authority on
`main`.
