# Compliance Boundaries — HOA Management Platform

**Status:** Canonical (constraint doc — ranks just below the decision log) · **Change control:**
expanding a boundary requires an explicit human-owner ruling recorded in `DECISION_LOG.md`

This platform touches money movement, resident PII, biometric voiceprint data, and legal
interpretation under CCIOA/state law. Per the operating model, **the compliance boundary is written
before features are built**, features are built *inside* it, and the most conservative defensible
posture is the default. This is a capability matrix + a hard never-do list + open questions. It is
**not legal advice**; items marked `LEGAL-REVIEW` require sign-off from a qualified attorney before
the capability ships.

---

## 1. Posture (defaults)

- **Advisory + record-keeping first.** The platform records, classifies, routes, and *initiates on
  approval.* It does not autonomously decide legal questions, move funds on its own authority, or
  act as the professional of record (CPA, attorney, money transmitter).
- **Human-in-the-loop for every Tier-D action** (money movement, real-party comms, prod changes,
  voiceprint capture) until earned down by recorded evidence + a ruling.
- **Cite or abstain** on all legal/fee/financial conclusions.
- **Least data, least privilege, tenant-isolated** for everything.

---

## 2. Capability matrix

| # | Capability | Status | Governing concern | Risk | Condition to ship |
|---|---|---|---|---|---|
| C1 | Store & retrieve a tenant's governing docs; answer grounded, cited questions | **Allowed** | UPL (unauthorized practice of law) | Med | Answers cite the section; "unknown" when ungrounded; disclaimer that it's not legal advice |
| C2 | Interpret CCIOA/bylaws to state a legal conclusion or who-must-pay | **Restricted** | UPL | High | `LEGAL-REVIEW`; must cite section; framed as "the governing docs state…", not "you are legally required…"; appeal/human-review path present |
| C3 | Categorize/reconcile expenses; generate P&L, balance sheet, income statement, budget | **Allowed** | Practice of accountancy | Med | Framed as bookkeeping/reporting, not certified/audited statements; no "audited"/"CPA-certified" labels |
| C4 | Read bank balances / import bank data | **Restricted** | Financial-data access, aggregator terms | High | Via a sanctioned aggregator/API with tenant consent; credentials never in repo; scope read-only |
| C5 | Initiate a vendor/association payment | **Restricted (Tier-D)** | **Money transmission** | High | Recorded authorized approval every time; payment executed by a licensed processor of record — **platform is not the transmitter**; `LEGAL-REVIEW` |
| C6 | Notify board/management/owners/vendors (email/portal) | **Restricted (Tier-D)** | CAN-SPAM/TCPA, defamation (complaints) | Med | Consent + unsubscribe where applicable; complaints routed factually; sending to real parties gated |
| C7 | Owner-only vendor ratings & complaint intake | **Allowed** | Defamation, fairness | Med | Owner-verified voting enforced/tested; complaints stored factually, provided to mgmt co.; no publication beyond intended parties |
| C8 | Transcribe & store meeting audio; produce minutes | **Restricted** | Recording-consent law, open-meeting/records law | High | `LEGAL-REVIEW`; recorded consent from participants; retention limits; audio never in repo |
| C9 | Capture & use **voiceprint** for speaker-ID | **Restricted (Tier-D)** | **Biometric privacy** (e.g. BIPA-style statutes) | High | `LEGAL-REVIEW`; explicit written per-person consent; encrypted; deletable; graceful "unknown" without it |
| C10 | Tally recorded votes / determine motion pass/fail | **Allowed (with gate)** | Governance validity | Med | `(stream, seq)` ordering; correctness test that can go red; the tally is advisory record, board certifies |
| C11 | Use tenant data to "improve the model" | **Restricted** | Privacy, contract, PII in training | High | Only with explicit contractual consent + de-identification; no PII/financials into training without it |
| C12 | Per-tenant branding / logo use | **Allowed** | Trademark/licensing | Low | Tenant grants use for their own subscription only; isolated per tenant |
| C13 | Store resident PII (names, addresses, roster) | **Allowed** | Privacy | Med | Tenant-isolated, encrypted, access-controlled, deletion on request |

---

## 3. Hard never-dos (no exceptions without a recorded human ruling)

1. **Never move money without a recorded, authorized human/board approval in the loop.** No agent
   auto-pays.
2. **Never act as the money transmitter of record.** Funds move through a licensed processor.
3. **Never state a legal conclusion without citing the governing section**, and never phrase it as
   personal legal advice.
4. **Never capture or store voiceprint/biometrics without explicit recorded consent.**
5. **Never record/store meeting audio without participant consent** consistent with jurisdiction.
6. **Never commingle** the platform's own billing with an association's financials.
7. **Never train on or repurpose tenant PII/financials** without explicit contractual consent and
   de-identification.
8. **Never leak across tenants** — isolation failures are release blockers, not bugs to schedule.
9. **Never commit** secrets, credentials, resident PII, financial records, or raw audio to the repo.
10. **Never publish a resident complaint** beyond the parties named in the domain spec.

---

## 4. Open questions (resolve before the dependent capability ships)

- **OQ-1 (C5):** Which licensed payment processor / rails, and what exactly is our legal role in the
  flow? `LEGAL-REVIEW`.
- **OQ-2 (C4):** Which bank-data aggregator, under what terms, and is read-only scope guaranteed?
- **OQ-3 (C8/C9):** Colorado (and per-tenant state) recording-consent + biometric law specifics;
  one-party vs all-party consent; retention limits. `LEGAL-REVIEW`.
- **OQ-4 (C2/C10):** How far can the agent go in stating "who must pay" or "the motion passed"
  before it's UPL or an improper governance determination? Where is the human certification line?
- **OQ-5 (C11):** Exact contractual language + de-identification standard for any model-improvement
  use of tenant data.
- **OQ-6:** Data-residency / breach-notification obligations across the states we onboard.

Each open question is tracked to a decision-log entry when resolved; until then, the dependent
capability stays at its conservative status above.

---

## 5. Review cadence

Re-verify third-party terms (payment processor, aggregator, LLM/transcription providers) and the
legal landscape on a fixed schedule (at minimum each milestone boundary and any time a provider or
jurisdiction changes). Log the re-verification in the capability matrix's change history.

---

*Expanding any boundary in this document requires an explicit human-owner ruling recorded in
`DECISION_LOG.md`. Agents that encounter a gray area stop and report rather than widen the
boundary.*
