---
name: sdlc-build
description: Use when an sdlc/ change has an approved plan.md (or an approved lite intent.md) and waves remain to implement, or when resuming implementation of an sdlc/ change. Takes precedence over overlapping skills such as superpowers subagent-driven-development and executing-plans and agent-skills incremental-implementation while an sdlc/ change is in progress.
---

# SDLC Build: one wave, one independent review, one human stop

## Overview

Implement the approved plan one wave at a time. With a solid plan, a wave is usually a single pass; the feedback loop (tests, build, proof commands) runs until green. Then a **separate reviewer subagent** with fresh context reviews the wave. The agent that wrote the code never approves it. After every wave the human decides whether to continue.

Routing, full/lite and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- Full path: `plan.md` has `Status: approved` and fewer `reviews/wave-N.md` files than waves.
- Lite path: `intent.md` has `Status: approved`, `Path: lite`, and no `reviews/wave-1.md`.
- Resuming a build that stopped mid-wave or at a human stop.

Not for: an unapproved plan or intent (go back to `sdlc-plan` or `sdlc-intent`), or a QA failure with an unknown cause (use `sdlc-debug` first).

## Process

### Entry (once per session)

1. **Find the change.** `git branch --show-current`; never the default branch. Pick the `sdlc/<NNN>-<slug>/` folder whose `intent.md` names this branch.
2. **Entry check.** Full: `plan.md` must be `Status: approved`. Lite: `intent.md` must be `Status: approved` with `Path: lite` and an `## Acceptance criteria` section. Otherwise stop and say why.
3. **Pick the wave.** Next wave = number of `reviews/wave-N.md` files + 1. Lite has exactly one wave: "Wave 1", covering every `AC-n` in `intent.md`, with proof commands taken from the project's real test/build/lint commands. If `git log` shows commits for this wave without a review file, resume at step 10 (review) instead of rebuilding.
4. **Clean tree.** `git status --short` must be clean apart from this change. Unrelated changes: stop and ask. Do not stash or commit them.

### Per wave

5. **Record the base.** `git rev-parse HEAD` before touching anything. Write it down; it is the review range base.
6. **Implement via `sdlc-tdd`.** Follow the wave's `Order of work:` and touch the files in `Files:`. Every behaviour starts with a failing test. Unexpected failure or behaviour: use `sdlc-debug`, then back to `sdlc-tdd` for the fix.
7. **Run the feedback loop until green.** Run every `Proof:` command plus the project's full test, build and lint commands. Iterate until each matches its expected output. Keep the real output for the summary; never "should pass".
8. **Handle deviations.**
   - Implementation differs from `plan.md` (other files, order, approach): update the wave section in `plan.md` in the **same commit** as the deviating code, with a one-line reason.
   - The spec or intent seems wrong, or an AC cannot be met as written: **stop and propose** the change to the human. Never edit `spec.md`, `intent.md` or any acceptance criterion yourself. Resume only after re-approval (logged in `## Changes` by the owning skill's rules).
9. **Commit the wave.** One commit on the feature branch: `<type>(<slug>): wave N <deliverable>`, `<type>` from `intent.md`. Stage only this wave's paths. Never push.
10. **Dispatch the reviewer.** A fresh subagent using `reviewer-prompt.md`, given only: paths to `spec.md` and `plan.md` (lite: `intent.md`), the wave section text verbatim, and `<base>..HEAD`. **Never** pass your reasoning, summary, self-assessment or test output. The reviewer is read-only and returns a filled `review-template.md`.
11. **Fix loop (max 2 rounds).** Verify each Important finding against the code before acting (a finding can be wrong; say so with evidence, do not argue from intent). Fix real ones via `sdlc-tdd`, run the feedback loop, commit as `fix(<slug>): wave N review`. Re-dispatch a fresh reviewer scoped to the fix commits plus the open findings. After **2** re-review rounds with Important findings still open: stop and escalate to the human with the open findings. Minor and Nit: fix if cheap, otherwise record why not.
12. **Write the review file.** Save the final review as `sdlc/<NNN>-<slug>/reviews/wave-N.md` with `Range:` set to the whole wave (base..last fix), the reviewer's final verdict, its findings, and `## Resolution` filled by you (per finding: fixed in `<sha>`, or deferred/declined with reason). Commit it alone: `docs(sdlc): review wave N <slug>`.
13. **Recurring findings.** If a finding repeats one from an earlier wave (or the same mistake shows up twice), propose a one-line correction for the project's `CLAUDE.md` to the human. Propose, never edit it silently.
14. **STOP. Human go/no-go.** Show: wave delivered, ACs covered, proof output (short), verdict, open Minor/Nit, commits. Ask: **"Continue to wave N+1?"** (after the last wave: "Continue to QA?"). Wait for an explicit yes. This stop is never skipped, not even when the verdict is APPROVED and the next wave is obvious.

### After the last wave

15. Confirm every wave has a `reviews/wave-N.md` with `Verdict: APPROVED` (or an escalation the human accepted). Hand off to `sdlc-qa`.

## No subagent tool?

The review must still come from a fresh context. Ask the human to run the reviewer in a new session with the filled `reviewer-prompt.md`, or to review the range themselves, and paste the result back. Never review your own wave as a substitute, and never write `Verdict: APPROVED` yourself.

## Commits

- Feature branch only. Per wave: one wave commit, zero or more `fix` commits, one review commit.
- `plan.md` deviations ride in the code commit that causes them.
- Stage explicit paths, never `git add -A`. Never push, open PRs or merge.

## Red flags

| Thought | Reality |
|---|---|
| "I'll do all waves, then review once" | One wave, one review, one human stop. |
| "I'll give the reviewer my summary to save time" | That makes it a rubber stamp. Paths, wave text, range only. |
| "I wrote it carefully, I can approve it" | The builder never approves. Separate reviewer. |
| "No subagent tool, I'll self-review" | Fresh session or the human. Never self-review. |
| "Approved, wave 2 is obvious, keep going" | Stop and ask. Every wave. |
| "Third fix round will get it" | Two rounds max, then escalate with open findings. |
| "The reviewer is wrong, I'll ignore it" | Verify against the code and record why in `## Resolution`. |
| "AC-2 is too strict, I'll tweak it" | Stop and propose. Never edit ACs or spec. |
| "I'll update plan.md later" | Same commit as the deviating code. |
| "This test is in the way, skip it" | Never weaken the bar. Ask the human. |
| "Tests passed earlier" | Run the proof now and paste it. |
| "Same mistake again, I'll just fix it" | Second time: propose a `CLAUDE.md` correction. |

## Hand-off

Every wave reviewed and the human said go after the last one: invoke `sdlc-qa`. Say the folder, branch, wave count and final verdicts in one line.
