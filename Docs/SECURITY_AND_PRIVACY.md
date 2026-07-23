# Security & Privacy — HOA Management Platform

**Status:** Canonical (constraint doc) · **Change control:** PR + ADR for posture changes

The platform holds highly sensitive data for many tenants at once: association financials and bank
data, resident PII (names, addresses, roster), governing/legal documents, vendor records, meeting
audio, and **biometric voiceprints**. Security and privacy are architectural requirements, not
features. This document defines the required posture; specifics are implemented and tested under the
task packets that build each capability.

---

## 1. Tenant isolation (the top priority)

- **Two independent layers** (see `DATA_MODEL.md` §8): app-layer tenant scoping on every query
  **and** Postgres row-level security keyed on a per-request `app.tenant_id`. A bug in one layer
  must not leak data because the other still holds.
- A data-access call without a tenant scope is a **lint/review failure**.
- Isolation is a **tested invariant** (`tenant_isolation`), and a test that passes while returning
  another tenant's row is a **release blocker** (false-green corollary).
- Per-tenant branding/config and corpora are isolated; nothing bleeds across tenants in storage,
  retrieval, or rendering.

---

## 2. Encryption

- **In transit:** TLS everywhere; no plaintext service-to-service traffic.
- **At rest:** database and object storage encrypted; especially financial records, PII, audio, and
  voiceprints.
- **Secrets:** managed by a secrets manager, injected at runtime, **never committed** and never in
  client bundles. CI secret-scans `main`.
- **Field-level** encryption/tokenization considered for the most sensitive fields (bank
  identifiers, voiceprint templates).

---

## 3. Authentication & authorization

- Roles: resident/owner, board member, manager (management company), vendor, platform-admin.
- Authorization rules from the domain spec are enforced at the **command layer** and tested — e.g.
  **owner-only vendor voting**, board-approval-required payment paths, manager/board-only meeting
  deployment.
- Least-privilege service credentials; scoped, rotatable; read-only where possible (e.g. bank-data
  access).
- Full audit trail: every privileged action is an event with provenance (who/what/when).

---

## 4. Biometric voiceprint (special category)

- **Consent-gated (Tier-D).** Captured only with explicit, recorded, per-person consent; enabling
  capture for a tenant requires human approval.
- **Encrypted & isolated;** stored as templates, tenant-scoped, never in the repo.
- **Deletable on request;** deletion is honored and logged.
- **Graceful degradation:** speaker-ID falls back to "unknown / unlabeled speaker" whenever a
  voiceprint isn't consented or available — the product works without it.
- Governed by `COMPLIANCE_BOUNDARIES.md` C9/OQ-3 (`LEGAL-REVIEW` before shipping).

---

## 5. Meeting audio & documents

- Audio and uploaded governing docs are sensitive artifacts: encrypted, access-controlled,
  retention-limited, **never committed** to the repo, and subject to consent + records-law
  (`COMPLIANCE_BOUNDARIES.md` C8).
- Retention limits are explicit and enforced; deletion is honored and logged.

---

## 6. PII handling & data lifecycle

- **Data minimization:** collect only what a capability needs; prefer references over copies.
- **Purpose limitation:** tenant data is used to serve that tenant; any model-improvement use is
  governed by C11 (explicit contractual consent + de-identification).
- **Right to deletion:** resident/tenant deletion requests are honored across events (via
  compensating/redaction events where the append-only log requires it), projections, backups
  policy, and derived stores; the approach is documented per data class.
- **Breach notification** obligations tracked per jurisdiction (OQ-6).

> **Append-only vs. deletion.** The event log is immutable, which tensions with deletion rights.
> The resolution (crypto-shredding of per-subject keys, redaction events, and/or segregated PII
> stores keyed from the log) is an ADR to be written before PII capture ships — not left implicit.

---

## 7. Repo & supply-chain hygiene

- `.gitignore` from day one excludes `.env`, secrets, caches, build output, model weights, audio,
  and any real tenant data.
- Fixtures are **synthetic or anonymized** (see `CONTRIBUTING.md`); a CI guard blocks secrets, PII,
  and raw audio on `main`.
- Dependencies pinned; lockfiles committed; new deps are Tier-C (cross-family review), scanned for
  known vulnerabilities.

---

## 8. What is NOT yet decided (tracked)

- KMS/secret-manager choice; database + object-store providers and their encryption configuration.
- Deletion strategy for PII under an append-only log (ADR pending, §6).
- Aggregator/processor selection and their security posture (OQ-1, OQ-2).
- Data-residency requirements as tenants span states (OQ-6).

These are resolved by ADR before the dependent capability ships; until then the conservative
default (don't capture/store what we can't yet protect) holds.
