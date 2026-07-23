# Domain Spec — HOA Management Platform

**Status:** Canonical · **Change control:** PR; changes to agent scope or authority are Tier-C+

This is the product contract for the four AI virtual agents and the SaaS wrapper. It is derived
from the founder's handwritten concept notes (four pages: *Virtual Manager*, *Accountant +
Payables*, *Vendor Locator + Dispatch*, *Meeting Manager*) and the accompanying email. Where a note
implies an action with money, legal interpretation, comms to real people, or biometric capture,
this spec routes it through the human-in-the-loop and compliance rules in
`COMPLIANCE_BOUNDARIES.md` — the notes describe the *desired capability*; this spec describes the
*safe, auditable capability we will actually build.*

**Provenance of this spec:** transcribed from photographs of handwritten notes on 2026-07-23.
Ambiguous words are marked `[?]`. This is a faithful capture, not an expansion; new capability
beyond the notes must be added by PR and packet, not assumed.

---

## 0. Shared concepts

- **Tenant** = one association (HOA) or management company account. All data is tenant-isolated.
- **Parties** = resident/owner, board member, management company (manager), vendor. Every agent
  action names the party it is acting for and the party authorized to approve it.
- **The four agents** are consumers of the typed read API and producers of **evidence-bearing
  events** (never direct DB writers). See `ARCHITECTURE.md` §3, §7.
- **Legal grounding.** The reference jurisdiction is **Colorado (CCIOA — Colorado Common Interest
  Ownership Act)** plus applicable state/local law and the association's own governing documents
  (declaration, bylaws, covenants, rules, insurance). No agent states a legal/fee conclusion
  without citing the specific governing section (`cited_source` on the event). Other jurisdictions
  are out of scope until added by ADR.
- **Every inference carries evidence + confidence + "unknown".** Money and legal conclusions below
  threshold route to a human.

---

## 1. Virtual Manager (VM) — resident-facing hub

**Concept note (verbatim capture).** Header context: `<HOA Name>`, `<Address of property>`,
`<Management Company>`, `<Human Contact>`. Greeting: *"Hello, `<resident name>`, how may I help
you?"* with a chat input. Capabilities noted:

- Agent knows CCIOA, state law / regulations, local rules, and Assoc./community governing docs,
  insurance.
- Can answer questions / provide answers about any info contained above.
- Provides a summary of all requests the next day to the manager, with a recommendation if
  follow-up is needed.
- Understands billing / dues, assessments, and why.
- Right panel: **Open service tickets / requests** — item, date; check on status; vendor name +
  contact info.
- "Can appear as a 'real' person or AI-brain — looks impressive, capable, smart." (presentation
  preference; not a functional requirement for M1.)

**What we build (safe form).**

- A retrieval-grounded Q&A agent scoped to one tenant's governing docs + a curated CCIOA/state-law
  corpus. Answers **cite the governing section**; anything not grounded returns "unknown" +
  routes to the manager rather than guessing.
- Reads (never writes) `service_tickets`, `account_balances`, `ledger_entries` via the read API to
  answer status/billing questions. Opening or updating a ticket is a **command → event**, and any
  action beyond information (e.g. promising a payment, waiving a fee) requires manager/board
  authority and is Tier-C/D.
- Emits `request.logged` events for each resident interaction; a scheduled job produces the
  **next-day manager summary** as a projection over those events, with a recommendation flag.
- Billing/dues explanations cite the assessment basis; the agent never asserts an amount owed
  without reconciling to the ledger, and never *changes* a balance.

**Acceptance-relevant invariants:** grounded-or-unknown (no ungrounded legal/fee answer);
citations present; read-only unless an authorized command path is invoked; per-tenant corpus
isolation.

---

## 2. Accountant + Payables — bookkeeping agent

**Concept note (verbatim capture).**

- Can receive, categorize, and reconcile all expenses — either manually uploaded or auto-received
  from other virtual agents.
- Generate P&Ls, read bank account balances, generate balance sheets, income statements, and
  budgets.
- Tracks excess or surplus of budgets. Notifies board + management co. of bank-balance thresholds
  and CD maturity dates.
- Will check with other agents and clarify classification entries for income/expense.

**What we build (safe form).**

- Ingests expenses/deposits/bank data via the recognizer pipeline (real fixtures per format;
  retain-the-unknown). Each becomes an event; money is integer cents.
- **Categorization is an inference:** every `expense.categorized` event carries `evidence_type` +
  `confidence`; low-confidence or ambiguous entries are flagged for human/agent clarification (the
  "check with other agents / clarify classification" behavior) rather than silently booked.
- Financial statements (P&L, balance sheet, income statement, budget-vs-actual) are **projections**
  over the ledger — deterministic and rebuildable, reconciling exactly to the cent.
- Threshold + CD-maturity **notifications** are derived alerts; *sending* a notification to real
  board/management recipients is Tier-D (real-tenant comms) and gated.
- The agent **reports and proposes; it does not move money.** Any payment is the Vendor Dispatch
  approval→transmit path with a human/authorized approval (see §3 and `COMPLIANCE_BOUNDARIES.md`).

**Acceptance-relevant invariants:** money-is-integer; statements reconcile to source events;
categorization carries evidence/confidence; no autonomous fund movement; alerts are proposals until
approved.

---

## 3. Vendor Locator + Dispatch — vendor marketplace & payables workflow

**Concept note (verbatim capture).**

- Allows mgmt co. to upload and list vendors; can submit requests through the VM; requires board
  approval if the homeowner doesn't accept financial responsibility.
- Vendor records: insurance + bonds, contact info, contact person, and reviews left by homeowners —
  listed on a rating system by thumbs-up / thumbs-down. **Only owners can vote.** A complaint form
  is attached, sent to the VM, and provided to the management co. the next day.
- Vendors upload invoices, estimates, work orders for owner or board approval. If approved, payment
  is transmitted through the portal. If denied, a reason is given. All comms are provided to VM,
  board, owner, vendor.
- Will determine who needs to pay for what based on documents. Appeal / manual-review request is a
  button. The agent cites the specific section for its logic — *"Are you sure you'd like to appeal?
  This could incur add'l costs to you if appealed and decision upheld."*
- Can schedule with all parties through the portal.
- Can request proposals / quotes / estimates from vendors, request approval, follow up on status,
  deadlines.

**What we build (safe form).**

- Vendor directory + owner-only ratings + complaints, all as events (`vendor.listed`,
  `vendor.rated`, `vendor.complaint.filed`) projected into `vendors`. "Only owners can vote" is an
  authorization rule enforced at the command layer and tested.
- Invoice/estimate/work-order intake via recognizers → `invoice.submitted`; approval workflow is an
  explicit state machine (`approval.requested` → `approval.decided` / `appeal.filed` →
  `approval.decided`). **Who-pays-what** is an inference that **cites the governing section** and
  carries evidence/confidence; disagreement routes to the appeal/manual-review flow with the exact
  "are you sure…" confirmation and cost warning from the note.
- **Payment transmission is Tier-D** — the platform initiates a payment only after an authorized
  approval is recorded, and is not the money transmitter of record (see `COMPLIANCE_BOUNDARIES.md`).
  Every approval/denial/appeal and its recipients are logged; "all comms provided to VM, board,
  owner, vendor" becomes an auditable notification fan-out (sending to real parties is gated).
- Scheduling and RFQ/follow-up are event-driven workflows over the same directory.

**Acceptance-relevant invariants:** owner-only voting enforced + tested; approval state machine is
event-sourced and ordered by `(stream, seq)`; payment requires recorded authorized approval; appeal
flow cites section + shows cost warning; no silent who-pays determination.

---

## 4. Meeting Manager — meeting capture, minutes, motions & votes

**Concept note (verbatim capture).**

- Deployed by a manager or board member. Actively listens and will interject when clarification or
  procedure requires it.
- Memory: financials, bylaws, covenants, board members **with voiceprint**, state + local law, all
  resident names with addresses.
- Can listen and transcribe meetings, take minutes, timestamp motions, votes, ratifications, etc.
  Provides minutes and summaries.
- Transcribes and identifies board member and other speakers. Saves audio recording.
- Actively prompts board-member requests for motions, seconds, votes, whether it passes or fails,
  who voted which way.
- "Use Whisper?" Voice needs to be real-sounding, customizable.
- Understands board-member roles, responsibilities, duties, and board-member limits on powers.
- Has Virtual Manager capabilities and memory.

**What we build (safe form).**

- Transcription (candidate: Whisper) produces `utterance.transcribed` events; speaker-ID is an
  **inference with evidence/confidence** — a low-confidence speaker attribution is marked "unknown,"
  never guessed. Motions/seconds/votes/resolutions are ordered strictly by `(stream, seq)` so the
  tally is correct even with identical timestamps (the `vote_ordering` invariant).
- Minutes and summaries are **projections** over the meeting stream — rebuildable and auditable.
- **Voiceprint is biometric data (Tier-D to enable):** captured only with recorded per-person
  consent, encrypted, tenant-isolated, deletable on request (see `SECURITY_AND_PRIVACY.md`).
  Speaker-ID must degrade gracefully to "unknown / unlabeled speaker" when voiceprint isn't
  consented/available.
- "Interjects on procedure" and "understands board-member limits on powers" are **grounded,
  cited** behaviors — the agent references the bylaw/CCIOA section, and any procedural assertion it
  makes is logged with its citation. It advises; it does not rule.
- Saving audio: recordings are sensitive artifacts — encrypted, retention-limited, never committed
  to the repo, and subject to consent + records-law considerations (open-question in
  `COMPLIANCE_BOUNDARIES.md`).

**Acceptance-relevant invariants:** vote tally correct under same-timestamp ordering; speaker-ID
carries evidence/confidence with graceful "unknown"; voiceprint consent enforced; minutes rebuild
deterministically from the event stream.

---

## 5. The SaaS wrapper (from the email)

Beyond the four agents, the product needs (per the founder's email): tenant intake/onboarding;
user access control; per-tenant logo/branding; subscription + billing; service contracts;
troubleshooting/support; a feedback loop that can improve the model; a marketing website that
drives demo requests; and data privacy/integrity via encryption.

These are **platform capabilities**, specified here at contract level and built in M3 (breadth)
after the auditable core and first agent are proven:

- **Onboarding/intake** — creates a tenant, its governing-doc corpus, users, roles, and branding
  config. All tenant config is data, never hard-coded; branding never bleeds across tenants.
- **AuthN/Z & roles** — resident/owner, board, manager, vendor, platform-admin; authorization rules
  (e.g. owner-only voting) enforced at the command layer and tested.
- **Billing/subscriptions** — the platform's *own* billing to its customers; kept separate from
  association financials (never commingled in the tenant ledger).
- **Support & feedback** — feedback captured with consent; any use of tenant data to "improve the
  model" is governed by `COMPLIANCE_BOUNDARIES.md` (no training on tenant PII/financials without
  explicit contractual consent and de-identification).
- **Marketing site + demo requests** — public `apps/marketing`; lead data is not tenant data and is
  kept in its own store.
- **Encryption/privacy** — see `SECURITY_AND_PRIVACY.md`.

---

## 6. Cross-cutting derivation rules (the contract every agent obeys)

1. **Read via the seam, write via commands.** Agents read the typed read API and change state only
   by emitting commands that become validated events. No agent writes a projection or raw row.
2. **Cite or say unknown.** Any legal, fee, or financial conclusion cites its governing source or
   returns "unknown" and routes to a human. Confidence below threshold never auto-commits.
3. **Money and votes are exact and ordered.** Integer cents; `(stream, seq)` ordering; reconcile to
   source; a seeded-defect test proves each check can go red.
4. **Human corrections win and persist.** A human override supersedes any agent/heuristic and is
   itself an event.
5. **Sensitive actions are gated.** Money movement, real-party comms, and voiceprint capture are
   Tier-D and require explicit authorized approval every time until earned down by evidence.

---

*The handwritten notes are the seed, not the spec. Any capability beyond this document is added by
PR + task packet, reviewed cross-family where it touches money, votes, isolation, or compliance.*
