# Project Operating Model — HOA Management Platform

**Status:** Canonical · **Owner:** Ryan Gosnell · **Change control:** PR + decision-log entry only

**Purpose.** This is the single operating model for how the HOA Management Platform is
*decided, scoped, built, verified, reviewed, and recorded.* It is a synthesis of two
predecessor documents — an **Architecture & Engineering Charter** (the *what to build to*) and a
**Project Operating Model** (the *how work gets done*) — refined and re-instantiated for this
project's actual shape: a **multi-tenant, tenant-isolated cloud SaaS** of AI "virtual agents" for
community-association management, built as a **TypeScript event-sourced core + a Python AI/agent
layer**, developed largely autonomously by AI coding sessions under a human owner who holds final
merge authority.

It is the workflow constitution. The domain lives in the design canon (`ARCHITECTURE.md`,
`DATA_MODEL.md`, `DOMAIN_SPEC.md`, `COMPLIANCE_BOUNDARIES.md`, `SECURITY_AND_PRIVACY.md`). This
document governs *process*; those govern *substance*.

> **How to start a fresh agent session on this project:** point the session at `CLAUDE.md` first,
> then this file. Say: *"This is our operating model. Read it and the design canon, then work only
> the ACTIVE task packet. Do not write feature code without an ACTIVE packet that authorizes it."*

---

## 0. Project identity

```
Project name:            HOA Management Platform (working name)
One-line vision:         An auditable suite of AI virtual agents that runs the back office of a
                         community association — resident service, bookkeeping, vendor dispatch,
                         and board meetings — cheaper and more accurately than the status quo,
                         with every money-, vote-, and legal-interpretation event on an
                         auditable ledger.
Primary domain:          Multi-tenant cloud SaaS + LLM agent platform (regulated: money movement,
                         PII, biometric voiceprint, legal interpretation under CCIOA/state law)
Core tech direction:     TypeScript (strict) event-sourced core, API, and web app in a monorepo;
                         Python service layer for AI/agents (LLM orchestration, Whisper
                         transcription, voiceprint). Postgres (multi-tenant) as the system of
                         record. Fixed until changed by ADR.
Explicitly out of scope: (initial) Native mobile apps; non-US jurisdictions; the agents acting as
                         a licensed CPA, attorney, or money transmitter of record (see
                         COMPLIANCE_BOUNDARIES.md); any autonomous movement of funds without a
                         human/authorized approval in the loop.
Human owner:             Ryan Gosnell — sole merge authority, source of explicit rulings.
Reviewer:                A cross-family reviewer (a non-Claude model) performs independent review,
                         plus a same-family reviewer. See §6.
Source of truth repo:    https://github.com/LoFiGamerGuy/dev-hoa-management
Research objective:      Prove that a spec-first, dual-review, evidence-gated autonomous pipeline
                         can build and maintain a regulated multi-agent SaaS with a full audit
                         trail — the workflow is itself a deliverable.
```

Keep the vision sentence short enough to hold in one head. Every downstream scope call —
"is this in scope? is this drift?" — is adjudicated against it.

---

## 1. First principle — the repository is the brain

Nothing an agent or a chat concludes has authority until it is **committed to the repository
through a reviewed pull request.** Chat transcripts (any tool, any session) are working memory,
not a record. Brainstorms, agent recommendations, and design discussions enter the project
*only* as PRs into the docs tree or as input to a task packet.

**One exception:** an explicit ruling by the human owner binds the moment they state it, in any
session. The session that receives the ruling is responsible for getting it into `DECISION_LOG.md`
via PR at the next opportunity. **An unrecorded ruling is a defect, not a shortcut.**

This is what makes the project resilient to the fact that agent sessions are ephemeral and lossy.
The repo persists; the repo is trusted; nothing else is.

---

## 2. Authority / precedence order

When two sources conflict, the higher-ranked one wins **and the conflict is reported, never
silently resolved.** This order lives in exactly one place — the repo `README.md` — and no other
document may assert its own rank. (It is restated here for convenience; the README is
authoritative.)

1. **Explicit rulings by the human owner** (recorded in `DECISION_LOG.md`).
2. **`DECISION_LOG.md`**, then the fixed constraint docs (`COMPLIANCE_BOUNDARIES.md`,
   `SECURITY_AND_PRIVACY.md`).
3. **The ACTIVE task packet** — binding for the *scope, authorizations, and acceptance criteria of
   the current task only.* Never design or workflow authority.
4. **Workflow policy** (this operating model, `Docs/AGENT_OPERATIONS.md`, `AGENTS.md`).
5. **Design / architecture canon** (`ARCHITECTURE.md`, `DATA_MODEL.md`, `DOMAIN_SPEC.md`).
6. **The implementation backlog / milestone definition** (`Docs/IMPLEMENTATION_BACKLOG.md`).
7. **Living operational records** (capability matrix, failure log, recipes, benchmarks).
8. **The navigation index / `README.md`** — navigation only, never authority (except that it is
   the single home of *this* precedence list).
9. **Archive** — historical reference only.

**External-source rule:** first-party documentation and *verified observed behavior of our actual
tools* outrank third-party sources; verified observed behavior outranks documentation where they
conflict, with the discrepancy logged. For **legal/regulatory** content (CCIOA, state statute,
governing docs), the primary source text outranks any secondary summary, and the agents never
state a legal conclusion without citing the governing section (see `DOMAIN_SPEC.md` §"Legal
grounding").

---

## 3. The verification doctrine (the load-bearing rule)

> **Tool-reported success is not success.**

Every implementation claim must trace to **committed, independently verifiable evidence.** An
agent saying "done," or a tool returning exit 0, is a *claim* — not proof. Acceptance depends on
artifacts a *different party* can re-check:

- test results (unit / integration / end-to-end), run in CI
- build / typecheck output
- logs asserting expected tokens are present **and** unexpected ones are absent
- diffs / source-control state
- screenshots or recordings for anything visual or interactive
- exported ledger rows / projection snapshots for stateful operations

**Flag any acceptance criterion whose pass depends on uncommitted artifacts.** If the evidence is
not in the repo (or a linked, durable, append-only store), the criterion is not met.

**Corollary — false-green is the enemy.** A check that passes because it checks nothing is worse
than no check. Where a validator or test *could* silently pass, require a demonstrated **detected
failure on a seeded defect**: prove the check can go red before you trust it going green. This
applies with special force to (a) money-classification and reconciliation logic, (b) vote/motion
tallying, and (c) tenant-isolation boundaries — a test that "passes" while leaking another
tenant's data is a catastrophic false-green.

---

## 4. The unit of work — the task packet

All work flows through **task packets**: small, versioned, reviewable files in `Tasks/`, not
pasted prompts. **At most one packet is ACTIVE at a time** until the project demonstrably needs
parallelism (§8.1). No work proceeds without an ACTIVE packet that covers it — if none does, the
agent **stops and says so** rather than inventing scope.

### 4.1 Task packet template

```markdown
# TASK-<ID> — <short title>

**Status:** DRAFT | ACTIVE | COMPLETE | CANCELLED
**Branch:** task/TASK-<ID>
**Authority sources:** <decision-log entries, spec sections, policy docs this packet obeys>
**Baseline provenance:** <tag or commit this work starts from>
**Milestone context:** <where this sits in the roadmap; what gates it / what it gates>

## Goal
<One paragraph. What this packet proves or produces, and why it matters now.>

## Authorized
- <explicit list of what this session MAY do — files, systems, operations, risky actions>

## Not authorized
- <explicit list of what this session MUST NOT touch — the anti-scope list>

## Work items
1. <discrete, checkable pieces of work>

## Acceptance criteria (all required)
1. <measurable, binary pass/fail conditions, each tied to committed evidence>

## Stop conditions
- Stop and report rather than improvise if: <preconditions fail; a dependency is missing; a
  risky threshold would be crossed; the same operation fails twice; any criterion can't be met
  as written; a compliance boundary would be crossed>.

## Risks
- <risk → mitigation> pairs.
```

### 4.2 Status semantics

`DRAFT` = proposal, not yet approved. **Merging the packet's PR to `main` is the approval act and
sets it `ACTIVE`** — no separate status edit to begin. The executing agent sets `COMPLETE` (or
`CANCELLED`) in the completion PR.

### 4.3 Why "Not authorized" is mandatory

The anti-scope list is where scope discipline actually lives. It converts "use good judgment" into
a checkable boundary a reviewer can enforce. A packet without an explicit anti-scope list invites
drift and is itself a review blocker.

---

## 5. The completion report

Every task ends with a completion report committed *alongside the work*, in this fixed format:

```
1.  Goal
2.  Operations attempted (per subsystem / tool)
3.  Direct source changes
4.  Verification performed  ← the evidence, linked
5.  Result
6.  Failures or partial failures
7.  Recovery actions
8.  Files / artifacts changed
9.  Commit hash
10. Next recommended task
```

**No completion claim without verification evidence (§3).** The completion report is the artifact
the independent reviewer reviews.

---

## 6. Roles and the review layers

| Role | Responsibility |
|---|---|
| **Human owner** (Ryan) | Sole merge authority on `main`; source of explicit rulings; final acceptance; sole approver of Tier-D operations (§9). |
| **Strategy / HQ layer** (optional) | Drafts task packets and design amendments; reviews milestone results; challenges scope drift. Produces *proposals*; authority arrives only on merge. |
| **Local orchestrator** | The technical-lead session. Reads the ACTIVE packet, plans, dispatches work, assembles the completion report. |
| **Worker sessions / subagents** | Scoped executors dispatched by the orchestrator; run in isolated branches/worktrees. |
| **Same-family reviewer** | A fresh-context Claude session that re-runs the gates and reviews adversarially. Catches mechanical/transport bugs and discipline lapses. |
| **Cross-family reviewer** | **A non-Claude model** (e.g. a different vendor's model). Reviews independently to break correlated blind spots. This is the point — same-family reviewers share the author's assumptions. |
| **Independent reviewer (role)** | Whoever reviews work they did *not* author. **Never pushes fixes** — reviewer and writer stay separate. |
| **Ideation chats** | Brainstorming only. Output enters only as PRs or packet input; never cited as authority. |

**Review-layers principle.** No single layer validates its own output. The executor's own
discipline catches transport/mechanical bugs; outside context catches missing-artifact and
premature-assumption errors; the **cross-family** reviewer catches overcorrections, gameable
evidence chains, and the correlated blind spots a same-family pass shares with the author.
**Preserve all layers even when it is slower.** A closed writer↔reviewer loop shares one context
and cannot supply outside perspective.

**Cross-family review is mandatory (not optional) for any change that touches:** money movement or
financial classification, vote/motion tallying, tenant-isolation or auth boundaries, the event
schema or a migration, or a compliance boundary. For lower-risk changes a same-family review plus
adversarial verification may suffice; the packet states which level applies.

> **Reviewer doctrine** lives in `AGENTS.md`. In brief: the reviewer enforces §3 (evidence), the
> append-only decision log, the ACTIVE packet's "Not authorized" list, tenant-isolation and
> compliance boundaries, and flags silent weakening of acceptance criteria. Severity:
> **blocker / should-fix / note.** Verdict: **APPROVE** or **REQUEST CHANGES.** File + line for
> every finding.

---

## 7. Decision log and ADRs

### 7.1 Decision log — append-only

`DECISION_LOG.md` is a single append-only list of numbered decisions (`D1`, `D2`, …). **Any
modification to an existing line is a blocker.** Corrections arrive as new entries or superseding
banners — never silent in-place edits. Inherently-sequential evidence (event ledgers, failure
logs) follows the same rule: append and supersede via labeled errata, never rewrite.

### 7.2 ADRs

Non-trivial architecture choices get an ADR in `ADRs/`. Template:

```markdown
# ADR-NNNN — Title
- Status: Proposed | Accepted | Superseded by ADR-NNNN
- Date: YYYY-MM-DD
- Task: TASK-<ID>
- Relates to: <decision-log entries, spec sections, other ADRs>

## Context
What forced a decision. Link evidence rather than restating it.

## Decision
What was decided, stated imperatively. If it deviates from a canonical doc, name the doc/section.

## Consequences
What becomes easier, what becomes harder, what is now locked in. Include follow-up obligations.

## Alternatives considered
Each rejected option with the one-line reason it lost.
```

---

## 8. Git and execution discipline

- Work on `task/TASK-<ID>` branches. **No autonomous merges to `main`** — merge is the human
  owner's act.
- **No force-push or history rewrite on published branches.**
- Never version generated/derived artifacts (build output, caches, dependency trees, `.env`,
  local state, model weights, audio recordings, any real tenant data). Maintain `.gitignore` from
  day one.
- **Draft-PR convention:** a branch pushed before its work is complete opens as a **DRAFT** PR and
  is marked ready-for-review only when the completion report is committed — so automated review
  always fires against a finished, coherent state.
- **Checkpoint before risk:** clean checkpoint commit before any destructive or hard-to-reverse
  operation (migrations, bulk edits, anything Tier-C+).
- **Idempotency:** prefer operations that re-run without duplicating or corrupting state. Re-running
  a recipe should converge, not accumulate.
- **Secrets & data never committed.** CI runs a secret scan and a "no real tenant data / no PII /
  no raw audio" guard on `main`. Fixtures are synthetic or anonymized (see `CONTRIBUTING.md`).

### 8.1 Parallelism (only when genuinely needed)

Premature parallelism infrastructure is scope creep. When a task *does* need it: workers run in
**isolated git worktrees** on sub-branches (`task/TASK-<ID>-<worker>`), pushed only by the
orchestrator, merged into the task branch, never directly to `main`. **Strict file ownership** —
agents own disjoint files. The moment packages inter-depend, switch to an **integration branch +
single owner** for the wiring and add a cross-package integration gate.

**Single-writer rule for any shared mutable resource.** If more than one agent could mutate one
stateful thing (a shared dev database, a deployment target, a live tenant), exactly **one** holds a
lock at a time; the rest are read-only. Stateful mutations never run in parallel. Isolated,
side-effect-free source work is the only thing that safely fans out.

---

## 9. Autonomy tiers

Classify operations by blast radius and gate them accordingly.

| Tier | Examples | Gate |
|---|---|---|
| **A — safe** | reads, inspections, non-destructive queries, running tests | none |
| **B — routine writes** | create/edit files in scoped areas, new code behind tests | normal review |
| **C — significant** | schema/migration changes, bulk edits, new external dependency, new agent capability | checkpoint commit first + cross-family review |
| **D — destructive / irreversible / regulated** | deletions, prod migrations, deploys, **any movement of money**, sending comms to real residents/board/vendors, enabling voiceprint capture, external side effects on real tenants | **explicit human approval every time** until earned down by evidence |

Tiers are earned down, not assumed. An operation stays gated until repeated *verified* evidence
justifies promotion. **Tool presence is never evidence of reliability** — only executed, verified
runs are. Note: several HOA operations that look routine (transmitting a vendor payment, emailing
the board, casting/tallying a recorded vote) are **Tier-D by domain** and never auto-promote out
of human approval without an explicit ruling recorded in the decision log.

---

## 10. Living operational records (for anything unproven you depend on)

The AI/agent layer, the LLM providers, the transcription/voiceprint stack, and any third-party
financial/data integration are **not yet proven reliable.** Treat their reliability as an explicit
research target and maintain living records under `Docs/ops/`:

- **Capability matrix** — what operations are proven, each status backed by *executed* probes,
  never tool presence. Silent demotions/reversals are flagged.
- **Failure log** — every meaningful failure, fixed entry template. Failures are research data.
- **Recipe library** — every repeatable success captured as a reusable, idempotent recipe.
- **Recovery playbook** — how to return to a known-good state after each known failure mode.
- **Benchmarks** — timing, cost, and success-rate data; the basis for promoting an operation's tier
  (including model accuracy on financial classification and vote tallying, which gate Tier-D
  promotion).

---

## 11. Document manifest and hygiene

`Docs/DOCUMENT_MANIFEST.md` classifies every doc: **Canonical** (authoritative, maintained),
**Supplemental** (canonical-adjacent, non-authority), **Superseded** (historical), **Retired
filenames** (do not recreate). New documents are classified when introduced. Compiled/generated
editions are banner-marked, never edited, never cited as authority.

Two routing files, kept to *routing and hard invariants only* — never design authority:

- **`CLAUDE.md`** — the standing session constitution: what to read before any work, the condensed
  authority order, and the hard invariants (with their decision-log numbers). Where it appears to
  conflict with the docs tree, the docs win *and the conflict is reported.*
- **`AGENTS.md`** — the independent reviewer's doctrine (§6), including the cross-family mandate.

---

## 12. Bootstrapping (the M0 sequence)

Generate these in order; each is a small PR the human owner merges. (Items marked ✓ are produced
in this first pass.)

1. ✓ **`DECISION_LOG.md`** — seeded with the fixed choices as `D1…Dn`.
2. ✓ **`README.md`** — reading order + the single home of the precedence order (§2).
3. ✓ **`CLAUDE.md`** — routing + hard invariants (§11).
4. ✓ **`AGENTS.md`** — reviewer doctrine incl. cross-family (§6).
5. ✓ **`Docs/DOCUMENT_MANIFEST.md`** — classify the docs (§11).
6. ✓ **`Docs/AGENT_OPERATIONS.md`** — roles, phases, task lifecycle for this project.
7. ✓ **Design canon** — `ARCHITECTURE.md`, `DATA_MODEL.md`, `DOMAIN_SPEC.md`,
   `COMPLIANCE_BOUNDARIES.md`, `SECURITY_AND_PRIVACY.md`.
8. ✓ **`Docs/IMPLEMENTATION_BACKLOG.md`** — milestones with a hard first-milestone definition and a
   stop-gate: nothing past the first milestone is built until the first slice is verified and
   accepted.
9. ✓ **`Tasks/TASK-M0-001.md`** — the first packet: a **restorable baseline** (repo, CI skeleton,
   ignore rules, a reproducible smoke test, a tagged baseline commit). Deliberately the
   *lowest-risk* work — no irreversible operations — so the risky work later has something to fall
   back to.

### 12.1 First-milestone discipline

Define the first usable slice as the **smallest thing that proves the core thesis**, with
**measurable, evidence-backed acceptance criteria**, then refuse everything not required to reach
it. For this project the core thesis is *"an auditable event-sourced core can record and rebuild
HOA financial + governance state deterministically, and one agent can safely read it."* Prove the
hard part (auditable, deterministic, tenant-isolated ledger + one read-only agent) before investing
in breadth across all four agents. See `IMPLEMENTATION_BACKLOG.md` for the exact M1 criteria.

---

## 13. Non-negotiables checklist (mirrored in `CLAUDE.md`)

- [ ] One task packet ACTIVE at a time until parallelism is demonstrably required.
- [ ] No work without an ACTIVE packet covering it — if none does, stop and say so.
- [ ] Every implementation claim carries committed, independently verifiable evidence.
- [ ] Tool-reported success is never treated as success.
- [ ] The decision log is append-only; corrections supersede, never rewrite.
- [ ] No autonomous merges to `main`; no force-push / history rewrite on published branches.
- [ ] Checkpoint commit before any destructive or hard-to-reverse operation.
- [ ] Tier-D operations (money movement, real-tenant comms, prod migrations, voiceprint capture)
      require explicit human approval every time.
- [ ] Exactly one writer mutates any shared stateful resource at a time.
- [ ] Cross-family review is performed for money, votes, tenant-isolation, schema, and compliance
      changes.
- [ ] No secrets, PII, real tenant data, or raw audio committed; fixtures are synthetic/anonymized.
- [ ] New documents are classified in the manifest when introduced.
- [ ] Reviewer and writer stay separate; all review layers preserved.
- [ ] Chat is never authority until merged via PR (except a recorded human ruling).
- [ ] Agents never state a legal/financial conclusion without citing the governing source.

---

*This operating model is itself subject to its own rules: change it only via PR, record the change
in the decision log, and let the reviewer check it.*
