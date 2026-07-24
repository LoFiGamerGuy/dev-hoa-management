# Document Manifest

Every document is classified here when introduced. **Canonical** = authoritative + maintained.
**Supplemental** = canonical-adjacent, non-authority. **Superseded** = historical. **Retired
filename** = do not recreate. Compiled/generated editions are banner-marked, never edited, never
cited as authority.

| Document | Class | Role |
|---|---|---|
| `README.md` | Canonical (navigation) | Reading order; **single home of the precedence order** |
| `CLAUDE.md` | Canonical (routing) | Session constitution: what to read + hard invariants |
| `AGENTS.md` | Canonical (routing) | Reviewer doctrine incl. cross-family mandate |
| `DECISION_LOG.md` | Canonical (append-only) | Numbered decisions D1…Dn |
| `Docs/PROJECT_OPERATING_MODEL.md` | Canonical | How work is decided/scoped/built/verified/recorded |
| `Docs/ARCHITECTURE.md` | Canonical | Architecture canon (cloud, event-sourced, layered) |
| `Docs/DATA_MODEL.md` | Canonical | Event envelope, projections, migration 0001, invariants |
| `Docs/DOMAIN_SPEC.md` | Canonical | The four agents + SaaS wrapper; derivation rules |
| `Docs/COMPLIANCE_BOUNDARIES.md` | Canonical (constraint) | Capability matrix, never-dos, open questions |
| `Docs/SECURITY_AND_PRIVACY.md` | Canonical (constraint) | Isolation, encryption, auth, biometrics, PII |
| `Docs/IMPLEMENTATION_BACKLOG.md` | Canonical | Milestones + hard first-milestone stop-gate |
| `Docs/AGENT_OPERATIONS.md` | Canonical | Roles, phases, task lifecycle for this project |
| `Docs/DOCUMENT_MANIFEST.md` | Canonical | This file |
| `CONTRIBUTING.md` | Canonical | Contribution + fixture-anonymization policy |
| `Docs/BRANCH_PROTECTION.md` | Supplemental | GitHub branch-protection setup that enforces the operating model |
| `.github/PULL_REQUEST_TEMPLATE.md` | Supplemental | Per-PR checklist operationalizing §13 + reviewer doctrine |
| `.github/CODEOWNERS` | Supplemental | Routes required review on authority-bearing + high-risk paths |
| `ADRs/ADR-0001-cloud-multitenant-posture.md` | Canonical (ADR) | Cloud multi-tenant vs local-first |
| `ADRs/ADR-0002-ts-core-python-agents.md` | Canonical (ADR) | TS core + Python agent layer |
| `ADRs/ADR-0003-review-topology.md` | Canonical (ADR) | Same-family + cross-family review topology |
| `Tasks/TASK-M0-001.md` | Canonical (task packet) | First packet: restorable baseline |
| `Tasks/TASK-M1-001.md` | Canonical (task packet) | M1 auditable core: event store, projection, invariants |
| `Docs/ops/*` | Supplemental (living) | Capability matrix, failure log, recipes, recovery, benchmarks (created when the risky dependency is first used) |

**Retired filenames (do not recreate):** none yet.

**Superseded:** none yet.

*New documents must be added to this table in the same PR that introduces them.*
