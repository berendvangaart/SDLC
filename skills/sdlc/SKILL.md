---
name: sdlc
description: Use when starting, resuming, or asking where you are in an sdlc/ change (a feature, fix or chore tracked as intent.md, spec.md, plan.md, reviews and qa.md under sdlc/<NNN>-<slug>/), or when the user says "sdlc" or wants to build something with the AI-native flow. The sdlc-* skills take precedence over overlapping skills such as superpowers brainstorming/writing-plans and agent-skills spec-driven-development/planning-and-task-breakdown/interview-me, and superpowers subagent-driven-development/executing-plans/verification-before-completion/finishing-a-development-branch while an sdlc/ change is in progress.
---

# SDLC: entry and router

## Overview

A chain of committed artifacts takes a change from idea to documented feature. Each stage reads the previous artifact and writes the next one. The files are the audit trail: who asked for what, what was decided, what was built, who approved it.

Core rules:
- Nothing is implemented without an approved plan.
- The agent that wrote the code never approves it. A separate reviewer agent with fresh context does that.
- "Done" needs pasted evidence (command output, screenshot path), never "looks right".
- Humans stay at the gates and review what the agent produced and flagged.

## When to use

- The user starts a feature, fix or chore and wants the `sdlc` flow.
- An `sdlc/` folder exists for the current branch and work resumes.
- The user asks "where are we?" or "what's next?" on an sdlc change.

**Precedence:** while working on an `sdlc/` change, the `sdlc-*` skills own the intent-to-docs flow. They win over superpowers `brainstorming`, `writing-plans`, `subagent-driven-development`, `executing-plans`, `verification-before-completion` and `finishing-a-development-branch`, and over agent-skills `spec-driven-development`, `planning-and-task-breakdown` and `interview-me`. Do not invoke those for the same stage.

## The flow

```
idea → sdlc-intent → [human approves intent.md]
     → sdlc-spec   → [human approves spec.md]
     → sdlc-plan   → [human approves plan.md]
     → sdlc-build  → wave 1 → reviewer agent → [human: next wave?] → wave 2 → …
     → sdlc-qa     → QA agent verifies every AC → [human accepts qa.md]
     → sdlc-docs   → [human approves docs]
```

`sdlc-tdd` (red, green, refactor) and `sdlc-debug` (root-cause debugging) support `sdlc-build` and `sdlc-qa`. They also trigger on their own outside the flow.

## Artifact layout (in the target project)

```
sdlc/<NNN>-<slug>/
  intent.md
  spec.md
  plan.md
  reviews/wave-1.md, wave-2.md, …
  qa.md
```

`NNN` is a zero-padded 3-digit number: the next free one under `sdlc/` (`001` if none).

## Process: find where the change stands

1. Run `git branch --show-current`. Never commit on the default branch. A new idea starting there is fine: `sdlc-intent` creates the branch first.
2. List `sdlc/*/`. Pick the folder whose `intent.md` names this branch in `Branch:`. None and the user brings a new idea: route to `sdlc-intent`. Several candidates, or none while the user expects to resume: ask the user.
3. Check which artifacts exist and their `Status:`, then route:

| State of the change folder | Next skill |
|---|---|
| No folder yet (new idea) | `sdlc-intent` |
| `intent.md` exists, `Status: draft` | `sdlc-intent` (finish and get approval) |
| `intent.md` approved, `Path: full`, no `spec.md` | `sdlc-spec` |
| `spec.md` draft | `sdlc-spec` |
| `spec.md` approved, no `plan.md` | `sdlc-plan` |
| `plan.md` with `Status: draft` | `sdlc-plan` |
| `intent.md` approved, `Path: lite`, no `reviews/wave-1.md` yet | `sdlc-build` (single wave from the intent's acceptance criteria; no plan needed) |
| `Path: full`, `plan.md` `Status: approved`, waves remaining (fewer `reviews/wave-N.md` than waves) | `sdlc-build` |
| Any `<branch>-wave-*` branch exists (parallel build mode, `git branch --list '<branch>-wave-*'`) | `sdlc-build` (resume its parallel waves) |
| All waves reviewed (a lite change is one wave: `reviews/wave-1.md` exists), no `<branch>-wave-*` branches remain, no `qa.md` | `sdlc-qa` |
| `qa.md` `Verdict: FAIL`, `Path: full`, no fix wave in `plan.md` after the FAIL (check A below is empty) | `sdlc-qa` step 9: add the fix wave as the last wave under `## Waves`, human approves, commit |
| `qa.md` `Verdict: FAIL`, fix wave planned (full) or lite, no review file after the FAIL (check B below is empty) | `sdlc-build` (fix wave; `sdlc-debug` inside it if the cause is unknown) |
| `qa.md` `Verdict: FAIL`, fix wave reviewed (check B non-empty) | `sdlc-qa` (re-run all ACs) |
| `qa.md` with `Verdict: PASS`, `Path: full`, no feature doc yet (look in the project's docs location, default `docs/features/<slug>.md`) | `sdlc-docs` |
| `qa.md` PASS and (docs done, or `Path: lite`, which skips docs unless the human asks) | Done. Tell the user. Pushing and merging stay manual. |

   FAIL checks, with `<dir>` the change folder and `Q=$(git log -1 --format=%H -- <dir>/qa.md)` (the commit of the current `qa.md`): A = `git log --oneline $Q..HEAD -- <dir>/plan.md`, B = `git log --oneline $Q..HEAD -- <dir>/reviews/`.
4. Invoke that skill by name and follow it. Tell the user in one line where the change stands.

## Full or lite

Propose a path when starting. **The human decides.** Record it in `intent.md` as `Path: full|lite`.

| | Full | Lite |
|---|---|---|
| Use for | Anything larger, riskier, or unclear | Small, low-risk change: one wave, no new interfaces |
| Stages | intent, spec, plan, waves, QA, docs | intent (with acceptance criteria), one wave, reviewer, QA |
| Skipped | nothing | spec, plan, docs (recorded in `intent.md`) |

Lite only if all hold: small, low risk, fits one wave, adds no new interface (API, schema, CLI, config format, public function). If any fails, propose full.

## Gates that are never skipped (full or lite)

1. Human approval of `intent.md`.
2. A separate reviewer agent per wave, given the spec, plan, wave and diff range, not the builder's reasoning.
3. QA with pasted evidence for every acceptance criterion.
4. Human go/no-go between waves (in `sdlc-build`'s parallel mode, between batches of independent waves).

## Branches and commits

- Branch convention: check the project's `CLAUDE.md` / `CONTRIBUTING.md` first. Otherwise `feat/<slug>`, `fix/<slug>`, `chore/<slug>` by the `Type:` in `intent.md`.
- Never commit to the default branch.
- Human approval of an artifact is permission to commit it on the branch: one commit per approved artifact. The approved plan (lite: intent) authorises the wave commits: one per wave (plus review fixes; a bug-fix wave commits its failing test first; parallel mode merges each wave branch back into the feature branch). The human stop after a wave (or batch) authorises continuing to the next.
- Never push, open PRs or merge the feature branch. The user does that.

## Changing approved artifacts

- `plan.md` may change during build, in the same commit as the deviating code.
- `intent.md` and `spec.md` change only with human re-approval, logged in `## Changes` (date, what, why, approved by). Anyone may propose a change. Nobody edits acceptance criteria alone to get green.

## Red flags

| Thought | Reality |
|---|---|
| "It's small, skip intent approval" | Lite path exists for that. The intent gate stays. |
| "I'll just brainstorm with the other skill" | `sdlc-*` takes precedence on an sdlc change. |
| "I wrote it, I can review it" | Dispatch a separate reviewer agent. |
| "Tests pass, no need to paste output" | Evidence is pasted, or it didn't happen. |
| "Wave 2 is obvious, no need to ask" | Stop after every wave (or batch, in parallel mode) for a human go/no-go. |
| "AC-3 is too strict, I'll loosen it" | Propose it. The human re-approves and it is logged. |
| "I'll commit to main this once" | Never. Branch first. |

## Hand-off

Name the next skill from the routing table and invoke it. The sdlc-* skills hand over to each other in order: `sdlc-intent`, `sdlc-spec`, `sdlc-plan`, `sdlc-build`, `sdlc-qa`, `sdlc-docs`.
