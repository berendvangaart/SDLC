# Design: `sdlc-*` skills for an AI-native development workflow

Date: 2026-12-06 · Status: approved

## Intent and the why

Berend wants a personal set of Claude Code skills that make his software
development workflow better by following *The AI-Native SDLC Playbook*
(Anthropic, L. Claxton). The core ideas taken from the playbook:

- **Code is no longer the bottleneck**; the steps around the build (plan,
  review, test) are. The skills speed those up without dropping control.
- **Every stage ends by committing an artifact the next stage reads**:
  `intent.md` → `spec.md` → `plan.md` → diff + tests → review findings → QA.
  The chain of files is the audit trail: who asked for what, what was decided,
  what the agent produced, who approved it.
- **Humans stay at the gates**, reviewing what the agent produced and flagged
  rather than starting each stage from scratch.
- **Nothing is implemented without an accepted plan.**
- **The agent that wrote the code never approves it**: reviews and QA are done
  by a separate agent with fresh context.
- **Always give Claude a feedback loop**: tests, builds, screenshots. "Done"
  requires pasted evidence.

From superpowers he wants to keep the engineering discipline: TDD,
systematic debugging, verification before claiming done. Those get baked into
this set so it does not depend on superpowers being installed.

## Goals

1. Skills covering: brainstorm → `intent.md` → `spec.md` → `plan.md` (in
   waves) → build wave-by-wave with a separate reviewer agent per wave →
   QA against the spec → feature documentation.
2. Supporting engineering skills: TDD and systematic debugging.
3. A `README.md` in this repo explaining how to use the skills and the
   thinking behind them (with a mapping to the playbook).
4. No installer: the user copies or symlinks skill folders into a project or `~/.claude/skills/` themselves (decided by Berend: skills matter, installation doesn't).

## Non-goals

- Release/deploy flow (CI/CD, hooks as approval gates, managed settings).
- Maintain stage (monitoring, control bands, Claude Tag).
- Continuous evals in CI for the skills themselves.
- A Claude Code plugin / marketplace package.
- Integration with Jira or other tracking tools (repo is the source of truth).

## Anti-goals (would be a failure even if it "works")

- Ceremony that slows small changes down: the flow must allow skipping
  stages for trivial work, explicitly.
- Skills that are so long Claude skims them; each `SKILL.md` stays focused.
- Reviews that rubber-stamp: a reviewer that shares the builder's context,
  or that is fed the builder's conclusions.
- Agents weakening the check to get green (editing/deleting tests during a
  fix).

## Constraints

- Plain Claude Code skills (folder with `SKILL.md` + frontmatter `name`,
  `description`), living in this repo under `skills/`, each folder self-contained so it can be copied
  into any project's `.claude/skills/` or `~/.claude/skills/`.
- All skill names use the `sdlc-` prefix (the entry skill is just `sdlc`).
- Format and writing style modelled on superpowers: frontmatter description
  says *when* to use it; body has the process, red flags, and helper prompt
  files next to `SKILL.md` for subagents.
- Superpowers content adapted for TDD/debugging is MIT-licensed; keep an
  attribution line in those skills and in the README.
- Must work in any project repo (language-agnostic).

## Approaches considered

1. **Claude Code plugin in this repo** (`bvg:*` namespace, local marketplace).
   Shareable and versioned, but more packaging overhead.
2. **Plain skills folder, symlinked into `~/.claude/skills/`.** Simplest;
   edits in the repo are live immediately. No namespace.
3. **Fork superpowers wholesale.** One coherent system, but ~3,400 lines to
   own and no upstream fixes.

**Picked: 2**, by Berend. Prefix `sdlc-` instead of `bvg`.

## The design (decided with Berend)

### Skills

| Skill | Reads | Writes | Purpose |
|---|---|---|---|
| `sdlc` | the change folder | — | Entry/router. Explains the chain, inspects which artifacts exist for a change, says which skill comes next. Also states that these skills own the intent→docs flow. |
| `sdlc-intent` | the user's idea | `intent.md` | Brainstorm one question at a time (analyst questions: problem, users, scope, success, constraints). Fill the intent template. User corrects/approves; then commit. |
| `sdlc-spec` | `intent.md` | `spec.md` | Requirements + design in one pass. **Flagged concerns first.** Numbered, testable acceptance criteria (`AC-1`, `AC-2` …). Every open question from intent is answered or carried forward. User approves; commit. |
| `sdlc-plan` | `intent.md`, `spec.md`, codebase | `plan.md` | Plan in **waves**: each wave is an independently working, verifiable deliverable with files that change, order of work, risks, proof (tests/commands), and which ACs it covers. Self-interrogation: what could break, riskiest wave, alternatives rejected. Bar: an engineer who never saw the conversation could build from it. User approves; commit. |
| `sdlc-build` | `plan.md`, `spec.md` | code, tests, `reviews/wave-N.md` | Implement one wave at a time using `sdlc-tdd`. Run the feedback loop until green. Then dispatch a **separate reviewer subagent** (fresh context; given only spec, plan, wave description and the diff range, not the builder's reasoning). Fix Important findings, re-review if needed, write `reviews/wave-N.md`. **Stop and ask the human before the next wave.** If implementation departs from the plan, update `plan.md` in the same commit. |
| `sdlc-tdd` | — | — | Red → green → refactor, adapted from superpowers. Bug fixes: failing test committed first; may not be edited during the fix. |
| `sdlc-debug` | — | — | Systematic root-cause debugging adapted from superpowers: reproduce, isolate, hypothesise, verify; fix with a failing test first (via `sdlc-tdd`). Used by build/QA whenever something fails unexpectedly. |
| `sdlc-qa` | all artifacts, running app | `qa.md` | After the last wave. A **separate QA subagent** checks every AC in `spec.md` against real evidence (test output, running the app, screenshots for UI). Pass/fail per AC with pasted evidence; failures go back to `sdlc-build`/`sdlc-debug`. |
| `sdlc-docs` | all artifacts + code | project docs | After QA passes. Writes documentation for the delivered feature: a feature doc in the project's docs location (default `docs/features/<slug>.md`: what it does, how to use/configure it, design decisions with links to intent/spec), and updates README / CLAUDE.md where the feature changes commands or conventions. User reviews; commit. |

### Flow and gates

```
idea → sdlc-intent → [human approves intent.md]
     → sdlc-spec   → [human approves spec.md]
     → sdlc-plan   → [human approves plan.md]
     → sdlc-build  → wave 1 → reviewer agent → [human: next wave?] → wave 2 → …
     → sdlc-qa     → QA agent verifies every AC → [human accepts qa.md]
     → sdlc-docs   → [human approves docs]
```

Each approved artifact is committed before the next stage starts.

### Full and lite paths

The `sdlc` entry skill proposes a path; the human decides.

- **Full**: intent → spec → plan → waves → QA → docs.
- **Lite** (small, low-risk changes): one short `intent.md` that includes
  acceptance criteria → a single wave → reviewer agent → QA. Spec, plan and
  docs are skipped. The skip is recorded in `intent.md` (`Path: lite`).
- **Never skipped, on either path**: the human approval of `intent.md`, the
  separate reviewer agent, and QA with evidence.

### Branches and commits

- **Branch name**: first look in the project's `CLAUDE.md`,
  `CONTRIBUTING.md` (and similar docs) for a branch convention and follow it.
  Otherwise use `feat/<slug>` for features, `fix/<slug>` for bug fixes,
  `chore/<slug>` for small tasks. The type is recorded in `intent.md`.
- `sdlc-intent` creates the branch before the first commit. Never commit to
  the default branch.
- **Approval is permission to commit** on that branch: one commit per
  approved artifact, one commit per wave (plus fix commits after review). The
  reviewer gets the wave's commit range as its diff.
- Pushing, opening PRs and merging stay manual (release flow is out of scope).

### Changing an approved artifact

- `plan.md` may be updated during build, in the same commit as the deviating
  code.
- `intent.md` and `spec.md` may only change with **human re-approval**. Each
  template ends with a `## Changes` log (date, what changed, why, approved
  by). The builder or QA may *propose* a change but never edits acceptance
  criteria on its own, so the bar cannot be quietly lowered to get green.

### Coexisting with other skill sets

Superpowers and the `agent-skills` plugin stay installed and overlap
(brainstorming, writing-plans, spec-driven-development,
planning-and-task-breakdown, TDD, debugging, interview-me). So:

- Every `sdlc-*` description and the `sdlc` entry skill state that while
  working on an `sdlc/` change, the `sdlc-*` skills take precedence.
- `sdlc-tdd` and `sdlc-debug` also trigger on their own outside the flow
  (implementing or fixing anything).
- The README lists the overlapping skills and how to disable them if they
  keep winning.

### Artifact layout in a target project

```
sdlc/<NNN>-<slug>/
  intent.md
  spec.md
  plan.md
  reviews/wave-1.md, wave-2.md, …
  qa.md
```

`NNN` is a zero-padded sequence number per project.

### This repository

```
README.md            how to use + philosophy + playbook mapping
skills/
  sdlc/SKILL.md
  sdlc-intent/SKILL.md, intent-template.md
  sdlc-spec/SKILL.md, spec-template.md
  sdlc-plan/SKILL.md, plan-template.md
  sdlc-build/SKILL.md, reviewer-prompt.md, review-template.md
  sdlc-tdd/SKILL.md
  sdlc-debug/SKILL.md
  sdlc-qa/SKILL.md, qa-agent-prompt.md, qa-template.md
  sdlc-docs/SKILL.md, feature-doc-template.md
docs/specs/          this design
```

## Calls made by Claude (reviewable)

- Human stop after every wave (confirmed by Berend).
- Branch naming feat/fix/chore unless the project says otherwise (Berend).
- Approval of an artifact or wave counts as permission to commit it on the
  feature branch (Claude's call).
- Small changes skip stages via the lite path (Berend); reviewer + QA are
  never skipped (Claude's call).
- `sdlc-*` must coexist with superpowers and agent-skills (Berend).
- Upstream artifacts change only with re-approval + `## Changes` log
  (Claude's call).
- QA runs once at the end against the spec; per-wave reviews check against
  the plan.
- Docs come after QA, so they describe verified behaviour.
- Artifacts live in `sdlc/<NNN>-<slug>/` inside each project.
- Coexistence with superpowers: README explains that superpowers'
  brainstorming/writing-plans may compete and how to disable them.

## Left to the builder

- Exact wording and length of each `SKILL.md` (aim: focused, < ~200 lines).
- Template field details beyond those named above.
- Review severity scale (suggest Important / Minor / Nit, as in the playbook's
  REVIEW.md).
- How skills are verified to trigger (manual trigger tests are fine).
