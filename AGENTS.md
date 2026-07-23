# AGENTS.md — Reviewer Doctrine

This file governs **independent review**. A reviewer reviews work it did **not** author and
**never pushes fixes** — reviewer and writer stay separate (operating model §6). There are two
review roles; a change may need both.

## The two reviewers

- **Same-family reviewer** — a fresh-context Claude session. Re-runs the gates, reads the completion
  report against the diff, checks discipline and mechanics.
- **Cross-family reviewer** — **a non-Claude model (different vendor).** Reviews independently to
  break correlated blind spots the author and same-family reviewer share. This is the point of the
  layer; do not skip it where it is mandatory.

**Cross-family review is MANDATORY for any change that touches:**
money movement or financial classification · vote/motion tallying · tenant-isolation or auth
boundaries · the event schema or a migration · a compliance boundary.
For lower-risk changes, same-family review + adversarial verification may suffice; the packet states
which level applies.

## What every reviewer enforces

1. **Evidence (operating model §3).** Every acceptance criterion traces to committed, independently
   verifiable evidence (tests in CI, build/typecheck output, diffs, logs asserting expected tokens
   present *and* unexpected absent, screenshots/recordings, exported ledger/projection rows). Flag
   any criterion whose pass depends on uncommitted artifacts.
2. **False-green.** For any check that could silently pass, require a demonstrated **detected
   failure on a seeded defect.** Especially: tenant isolation, money classification/reconciliation,
   vote tallying.
3. **The ACTIVE packet's "Not authorized" list.** Any change outside the packet's authorized scope
   is a **blocker**.
4. **Append-only decision log.** Any in-place edit of an existing decision line is a **blocker**;
   corrections must supersede.
5. **Invariants.** Append-only events as truth; rebuildable projections; agents write only via
   commands→events; no LLM call in derivation code; integer money; `(stream, seq)` ordering;
   evidence+confidence+"unknown"; dual-layer tenant isolation.
6. **Compliance & security.** No boundary crossed without a recorded ruling; no secrets/PII/real
   audio committed; Tier-D actions gated; legal/fee conclusions cite their source.
7. **Silent weakening.** Flag any quiet loosening of an acceptance criterion, threshold, or test.

## Severity & verdict

- Severity: **blocker** / **should-fix** / **note.**
- Verdict: **APPROVE** or **REQUEST CHANGES.**
- **File + line reference for every finding.** No finding without a location.

## What a reviewer does NOT do

- Does not push fixes (hand findings back to the writer).
- Does not merge (merge is the human owner's act).
- Does not accept "the tool said it passed" as evidence.
- Does not expand scope or design in a review.

## Reviewer output format

```
Verdict: APPROVE | REQUEST CHANGES
Cross-family review required: yes/no  (and: performed? by which model?)
Findings:
- [blocker] path/to/file.ts:120 — <one line: the defect + why>
- [should-fix] ... 
- [note] ...
Evidence checked: <tests/CI run, seeded-defect proof, isolation test, etc.>
```
