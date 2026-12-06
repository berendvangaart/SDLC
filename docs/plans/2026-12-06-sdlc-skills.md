# sdlc-* Skills Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Each wave below is one task: one implementer, then one **separate** reviewer agent, then a human go/no-go before the next wave.

**Goal:** A set of nine `sdlc-*` Claude Code skills and a README in this repo that implement the playbook's intent → spec → plan → waves → QA → docs flow.

**Architecture:** Plain skill folders under `skills/`; the user copies or symlinks them into a project's `.claude/skills/` or `~/.claude/skills/` themselves (no installer). Shared artifact formats (templates) live next to the skill that writes them. A shell checker (`tests/check-skills.sh`) is the feedback loop for every wave.

**Tech Stack:** Markdown (SKILL.md with YAML frontmatter), POSIX-ish bash (macOS default bash 3.2 compatible), git.

**Spec:** `docs/specs/2026-12-06-sdlc-skills-design.md` (read it before any wave).

## Global Constraints

- Skill folder name == frontmatter `name`. Names: `sdlc`, `sdlc-intent`, `sdlc-spec`, `sdlc-plan`, `sdlc-build`, `sdlc-tdd`, `sdlc-debug`, `sdlc-qa`, `sdlc-docs`.
- Frontmatter has exactly `name` and `description`; `description` starts with `Use when` and says when to trigger, not what the process is.
- Every `sdlc-*` description except `sdlc-tdd`/`sdlc-debug` mentions working on an `sdlc/` change and that it takes precedence over overlapping skills (superpowers brainstorming/writing-plans, agent-skills spec-driven-development/planning-and-task-breakdown/interview-me).
- `SKILL.md` ≤ 200 lines. Longer material goes into helper files in the same folder.
- Style modelled on superpowers: Overview → When to use → Process (numbered, checkable) → Red flags table → hand-off to the next skill.
- Artifacts in a target project: `sdlc/<NNN>-<slug>/{intent.md,spec.md,plan.md,reviews/wave-<N>.md,qa.md}`; NNN zero-padded 3 digits, next free number.
- Branch: follow project's `CLAUDE.md`/`CONTRIBUTING.md` convention, else `feat/<slug>`, `fix/<slug>`, `chore/<slug>`. Never commit to the default branch. Approval = permission to commit on the branch. Never push/merge.
- Gates never skipped (full or lite): human approval of `intent.md`, separate reviewer agent per wave, QA with pasted evidence, human go/no-go between waves.
- `intent.md`/`spec.md` change only with human re-approval, logged in `## Changes`.
- TDD/debug content adapted from superpowers (MIT, © Jesse Vincent): attribution line at the bottom of `sdlc-tdd` and `sdlc-debug` and in README. Sources: `~/.claude/plugins/cache/claude-plugins-official/superpowers/7.0.2/skills/{test-driven-development,systematic-debugging,requesting-code-review}/`.
- Respect user's global rules: commit only on the feature branch `feat/sdlc-skills` in this repo.

## Shared artifact formats (interfaces between skills)

Templates define these headings exactly; later skills parse them by heading.

- **intent.md**: `# Intent: <title>`, metadata lines `Author:`, `Date:`, `Status: draft|approved`, `Type: feat|fix|chore`, `Path: full|lite`, `Branch:`; sections `## Problem`, `## Proposed outcome`, `## Affected users and systems`, `## Constraints`, `## Non-goals`, `## Acceptance criteria` (required for lite, optional for full; `AC-1` …), `## Open questions`, `## Changes`.
- **spec.md**: `# Spec: <title>`, `Intent:` link, `Status:`; `## Flagged concerns` (first), `## Requirements`, `## Acceptance criteria` (`AC-1` … each testable), `## Design`, `## Open questions` (each marked `answered:` or `carried:`), `## Changes`.
- **plan.md**: `# Plan: <title>`, `Spec:` link, `Status: draft|approved`; `## Waves` with `### Wave N: <deliverable>` each containing `Delivers:`, `Covers: AC-x, …`, `Files:`, `Order of work:`, `Risks:`, `Proof:` (exact commands + expected output); then `## Risks and what could break`, `## Alternatives rejected`.
- **reviews/wave-N.md**: `# Review: wave N`, `Range: <base>..<head>`, `Verdict: APPROVED|CHANGES_REQUESTED`, `## Findings` grouped `Important` / `Minor` / `Nit` (max 5 nits), `## Resolution`.
- **qa.md**: `# QA: <title>`, `Verdict: PASS|FAIL`, table `| AC | Result | Evidence |` (PASS/FAIL, evidence = pasted command output or screenshot path), `## Failures and follow-up`.

## Review Focus

1. **Trivial change hits full ceremony** — a one-line fix must be routable to the lite path by `sdlc`; check `sdlc/SKILL.md` describes lite criteria.
2. **Reviewer contamination** — reviewer/QA prompts must not receive builder reasoning; check prompts contain only spec, plan, wave text, git range.
3. **Agent weakens the bar** — editing tests during a fix or ACs in spec; check `sdlc-tdd`, `sdlc-build`, `sdlc-qa` red-flag tables forbid both.
4. **Running on default branch / dirty tree** — `sdlc-intent` must check current branch and refuse to commit on default.
5. **Skill copied into a project's `.claude/skills/`** — skills must not reference paths outside their own folder (helper files are siblings), so a copied folder still works; covered by the checker's sibling-file check.

---

### Wave 1: Skeleton with the `sdlc` entry skill

**Delivers:** A working `sdlc` skill that explains the flow and routes full/lite, plus the checker.

**Files:**
- Create: `tests/check-skills.sh`, `skills/sdlc/SKILL.md`, `.gitignore`

**Interfaces:**
- Produces: `tests/check-skills.sh` (exit 0 = all good, prints one `FAIL: …` line per problem).

- [ ] **Step 0:** `git checkout -b feat/sdlc-skills` (repo has no commits yet; first commit includes `docs/`).
- [ ] **Step 1: Write the checker** `tests/check-skills.sh`. For each `skills/*/`: SKILL.md exists; frontmatter `name` equals folder name; `description` exists and starts with `Use when`; ≤ 200 lines; every backticked `*.md`/`*.sh` file referenced as a sibling (e.g. `` `reviewer-prompt.md` ``) exists in the folder; no SKILL.md references `../` or absolute paths into this repo.
- [ ] **Step 2:** Run `bash tests/check-skills.sh` → Expected: FAIL (no skills).
- [ ] **Step 3:** Write `skills/sdlc/SKILL.md`: flow diagram from the spec, artifact layout, how to find the current change (`sdlc/*/` on current branch, which artifacts exist → next skill), full vs lite criteria (lite = small, low-risk, one wave, no new interfaces; human decides), never-skipped gates, precedence statement over overlapping skills.
- [ ] **Step 4:** `bash tests/check-skills.sh` → Expected: exit 0, no `FAIL:`.
- [ ] **Step 5:** Commit `feat: sdlc entry skill and checker`.
- [ ] **Step 6: Separate reviewer agent** reviews the wave (see "Per-wave review" below). Then human go/no-go.

### Wave 2: Engineering practices — `sdlc-tdd` and `sdlc-debug`

**Delivers:** Two standalone skills usable in any session today.

**Files:** Create `skills/sdlc-tdd/SKILL.md`, `skills/sdlc-tdd/writing-good-tests.md`, `skills/sdlc-debug/SKILL.md`, `skills/sdlc-debug/root-cause-tracing.md`

- [ ] **Step 1:** Read the superpowers sources named in Global Constraints. Condense; keep: watch-it-fail rule, red/green/refactor, minimal code, rationalization red-flags; debugging: reproduce → isolate → hypothesise → verify, no fix without root cause, 3-failed-fixes-means-question-the-design.
- [ ] **Step 2:** Add the playbook rules: bug fix = failing test committed first, test may not be edited during the fix; "done" = pasted output of the project's test/build/lint commands (found in project CLAUDE.md); `sdlc-debug` hands the fix to `sdlc-tdd`. Descriptions: trigger on implementing/fixing anything (standalone), no precedence clause.
- [ ] **Step 3:** `bash tests/check-skills.sh` → exit 0. Attribution line present: `grep -l "Jesse Vincent" skills/sdlc-tdd/SKILL.md skills/sdlc-debug/SKILL.md` prints both.
- [ ] **Step 4:** Commit `feat: add sdlc-tdd and sdlc-debug`. Separate reviewer; human go/no-go.

### Wave 3: Plan stage — `sdlc-intent`

**Delivers:** Brainstorm-to-`intent.md` on a feature branch.

**Files:** Create `skills/sdlc-intent/SKILL.md`, `skills/sdlc-intent/intent-template.md`

- [ ] **Step 1:** Template with the exact intent.md headings above, plus the playbook's claims-status example in a comment for orientation.
- [ ] **Step 2:** SKILL.md process: read project context first; ask one question at a time in the originator's words (problem, who's affected, what better looks like, out of scope, success, constraints); propose Type and Path; for lite, collect ACs; determine branch name (convention lookup → feat/fix/chore); check not on default branch with uncommitted unrelated changes; create `sdlc/<NNN>-<slug>/intent.md`; human corrects/approves → set `Status: approved`, commit `docs(sdlc): intent <slug>`; hand off to `sdlc-spec` (full) or `sdlc-build` (lite).
- [ ] **Step 3:** Checker exit 0. Commit. Separate reviewer; human go/no-go.

### Wave 4: Design stage — `sdlc-spec` and `sdlc-plan`

**Delivers:** Approved intent → approved spec → approved wave plan.

**Files:** Create `skills/sdlc-spec/SKILL.md`, `skills/sdlc-spec/spec-template.md`, `skills/sdlc-plan/SKILL.md`, `skills/sdlc-plan/plan-template.md`

- [ ] **Step 1: `sdlc-spec`**: entry check `intent.md` has `Status: approved`; read codebase + any project skills/CLAUDE.md as policy; produce spec with flagged concerns first (contradicting policies, risks, unknowns); every intent open question → `answered:` or `carried:`; testable `AC-n`; human works through flagged concerns first, approves; commit.
- [ ] **Step 2: `sdlc-plan`**: entry check spec approved; plan-mode style (read-only exploration); waves where each is independently working and verifiable, each AC covered by ≥1 wave; Proof = exact commands; self-interrogation section (what could break, riskiest wave, alternatives rejected); bar: someone who never saw the conversation can build it; human approves; commit; hand off to `sdlc-build`.
- [ ] **Step 3:** Checker exit 0. Commit. Separate reviewer; human go/no-go.

### Wave 5: Build stage — `sdlc-build` with per-wave reviewer

**Delivers:** Wave-by-wave execution with independent review and human stops.

**Files:** Create `skills/sdlc-build/SKILL.md`, `skills/sdlc-build/reviewer-prompt.md`, `skills/sdlc-build/review-template.md`

- [ ] **Step 1: `reviewer-prompt.md`**: adapted from superpowers `code-reviewer.md`. Inputs only: paths to spec/plan (or intent for lite), the wave section text, `BASE..HEAD`. Checks: matches wave + plan, ACs covered by tests, bugs, security, tests not weakened, plan.md updated if deviated, spec untouched. Output in review-template format with verdict.
- [ ] **Step 2: SKILL.md**: entry checks (plan approved, or lite intent approved); per wave: record base SHA → implement via `sdlc-tdd` (use `sdlc-debug` on unexpected failures) → run Proof commands until green → commit wave → dispatch fresh reviewer subagent with the prompt → fix Important findings (re-review, max 2 loops then escalate to human) → write `reviews/wave-N.md`, commit → **stop: show summary + verdict, ask human "continue to wave N+1?"**. Deviation from plan → update plan.md in the same commit. Spec change needed → stop and propose, never edit. After last wave → hand off to `sdlc-qa`.
- [ ] **Step 3:** Checker exit 0 (verifies sibling files referenced). Commit. Separate reviewer; human go/no-go.

### Wave 6: QA and docs — `sdlc-qa` and `sdlc-docs`

**Delivers:** Evidence-based acceptance against every AC, then feature documentation.

**Files:** Create `skills/sdlc-qa/SKILL.md`, `skills/sdlc-qa/qa-agent-prompt.md`, `skills/sdlc-qa/qa-template.md`, `skills/sdlc-docs/SKILL.md`, `skills/sdlc-docs/feature-doc-template.md`

- [ ] **Step 1: `sdlc-qa`**: dispatch a fresh QA agent with only spec/intent ACs + how to run the project (CLAUDE.md commands, plan Proof). Agent runs real checks per AC (tests, run the app, screenshot via browser tool for UI), records PASS/FAIL with pasted evidence; no evidence = FAIL. Main session writes qa.md; FAIL → back to `sdlc-build`/`sdlc-debug` as a fix wave (re-reviewed), then QA re-run. Human accepts qa.md; commit.
- [ ] **Step 2: `sdlc-docs`**: entry check qa.md `Verdict: PASS`; find project docs location (existing `docs/` conventions, else `docs/features/<slug>.md`); template: what it does, how to use/configure, limitations, design decisions linking to intent/spec/plan; update README/CLAUDE.md if commands or conventions changed; lite path skips unless the human asks; human approves; commit. Final message: branch ready, push/PR is manual.
- [ ] **Step 3:** Checker exit 0. Commit. Separate reviewer; human go/no-go.

### Wave 7: README and end-to-end dry run

**Delivers:** Documented and proven skill set.

**Files:** Create `README.md`; Modify: any skill whose dry run exposed a gap.

- [ ] **Step 1: README**: what & why (playbook ideas, link/credit), the flow diagram, skill table, using the skills (copy or symlink `skills/sdlc*` into a project's `.claude/skills/` or `~/.claude/skills/`), quick start for full and lite path, artifact layout example, branches/commits rules, gates, coexistence (list overlapping superpowers/agent-skills skills and how to disable via `/plugin` or settings), what's out of scope (release, maintain), attribution.
- [ ] **Step 2: Make available for the dry run:** copy `skills/sdlc*` into the scratch repo's `.claude/skills/` (Step 3).
- [ ] **Step 3: Trigger + dry run** in a scratch git repo (`mktemp -d`, `git init`, tiny script): run `claude -p` prompts — "I have an idea for a feature", "fix this off-by-one", "start sdlc" — and confirm the expected skill loads (check output mentions it). Then walk the lite path once (intent → one wave → review → QA) and record findings; fix gaps in skills.
- [ ] **Step 4:** Checker exit 0. Commit `docs: README and dry-run fixes`. Separate whole-branch reviewer; human sign-off.

---

## Per-wave review (applies to every wave)

After the wave's commit, dispatch a **fresh** `general-purpose` subagent that has not seen the implementation conversation, with: the spec path, this plan path, the wave heading, and `git diff <base>..HEAD`. It checks the wave against its Delivers/Files/Steps, the Global Constraints, the Review Focus items relevant to the wave, and writing quality of the skill (clear trigger, checkable steps, no contradictions with other skills). Verdict APPROVED or CHANGES_REQUESTED with Important/Minor/Nit findings. Fix Important, re-review once, then report to the human and wait for go/no-go.
