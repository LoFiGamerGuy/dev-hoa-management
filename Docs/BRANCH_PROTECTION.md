# Branch Protection — enforcing the operating model on GitHub

**Status:** Supplemental (operational setup guide) · **Purpose:** make the operating model's
"human owns merge / no autonomous merge / evidence before merge" rules enforced by GitHub, not just
by convention.

This is a one-time (mostly) manual setup by the human owner, plus a checklist to re-verify. It maps
each operating-model rule to the GitHub setting that enforces it. Do this after the M0 PR merges so
the CI checks exist to require.

---

## 1. Why

The operating model says: no autonomous merges to `main`; no force-push/history rewrite on published
branches; every merge is human-approved; gates green before merge; reviewer ≠ writer. Left to
convention, an automated session *could* push straight to `main`. Branch protection turns these into
platform-enforced rules.

---

## 2. Configure protection on `main`

**Settings → Branches → Add branch ruleset (or "Add rule")** for `main`:

| Setting | Value | Enforces |
|---|---|---|
| Require a pull request before merging | ✅ | No direct pushes to `main` (D7) |
| — Require approvals | ✅ **1+** (2 recommended once a reviewer exists) | Human/independent review (§6) |
| — Dismiss stale approvals on new commits | ✅ | Re-review after changes; no stale green |
| — Require review from Code Owners | ✅ | Owner review on authority-bearing paths (`CODEOWNERS`) |
| Require status checks to pass | ✅ | Evidence before merge (D6) |
| — Required checks | `Sensitive-data guard`, `TypeScript (lint · typecheck · test)`, `Python agents (ruff · mypy · pytest)` | All gates green (operating model §"Gates") |
| — Require branches up to date before merging | ✅ | No stale-base merges |
| Require conversation resolution before merging | ✅ | No unresolved reviewer findings |
| Require linear history | ✅ (optional) | Clean, auditable history |
| Require signed commits | ✅ (optional, recommended) | Provenance of commits |
| Do not allow bypassing the above | ✅ | Rules apply to admins too |
| Restrict who can push to matching branches | ✅ owner only | Belt-and-suspenders on direct pushes |
| Allow force pushes | ❌ **off** | No history rewrite on `main` (D7) |
| Allow deletions | ❌ **off** | `main` can't be deleted |

> The three required-check names must **exactly match** the job `name:` values in
> `.github/workflows/ci.yml` (`Sensitive-data guard`, `TypeScript (lint · typecheck · test)`,
> `Python agents (ruff · mypy · pytest)`). They only appear in the "required checks" picker after the
> workflow has run at least once — so open the first PR, let CI run, then add them.

---

## 3. Recommended repo-wide settings

- **Settings → General → Pull Requests:** enable "Automatically delete head branches" (keeps task
  branches tidy after merge); keep "Allow merge commits" (or squash) per preference — the packet
  history + completion report are the audit trail either way.
- **Settings → Actions → General:** set workflow permissions to **read-only** by default; require
  approval for first-time contributors.
- **Optional — tag protection:** protect `baseline-*` tags so they can't be moved/deleted.
- **Secrets:** never store real provider keys in the repo; use **Settings → Secrets and variables →
  Actions** for CI secrets (none needed yet for M0/M1's local-Postgres tests).

---

## 4. Verification checklist (re-run after any settings change)

- [ ] A direct `git push origin main` is **rejected** (protection active).
- [ ] A PR cannot be merged while any of the three checks is red or pending.
- [ ] A PR cannot be merged without the required approval(s).
- [ ] Editing an authority-bearing file (e.g. `DECISION_LOG.md`) requests the Code Owner as reviewer.
- [ ] Force-push to `main` is rejected.
- [ ] New commits to an approved PR dismiss the stale approval.

---

## 5. Note on autonomous sessions

Automated coding sessions push **task branches** and open PRs; they never merge. Branch protection is
what guarantees that even if a session is instructed to "just merge it," GitHub refuses. The human
owner remains the only merge authority, now enforced by the platform.
