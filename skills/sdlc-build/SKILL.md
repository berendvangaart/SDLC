---
name: sdlc-build
description: Use when an sdlc/ change has an approved plan.md (or an approved lite intent.md) and waves remain to implement, or when resuming implementation of an sdlc/ change. Takes precedence over overlapping skills such as superpowers subagent-driven-development and executing-plans and agent-skills incremental-implementation while an sdlc/ change is in progress.
---

# SDLC Build: one wave, one independent review, one human stop

## Overview

Implement the approved plan one wave at a time. With a solid plan, a wave is usually a single pass; the feedback loop (tests, build, proof commands) runs until green. Then a **separate reviewer subagent** with fresh context reviews the wave. The agent that wrote the code never approves it. After every wave (in parallel mode, every batch of independent waves) the human decides whether to continue. Who builds is the human's choice of build mode: the main session, a builder subagent per wave, or parallel builders for independent waves.

Routing, full/lite and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- Full path: `plan.md` has `Status: approved` and fewer `reviews/wave-N.md` files than waves.
- Lite path: `intent.md` has `Status: approved`, `Path: lite`, and no `reviews/wave-1.md`.
- Resuming a build that stopped mid-wave or at a human stop.
- Fix wave after `qa.md` has `Verdict: FAIL` (committed first). It is the next wave number. Full: `sdlc-qa` has appended `### Wave N: Fix <short>` to `plan.md` (`Covers:` the failing ACs, `Proof:` their checks); build it like any wave. If the fix wave is not in `plan.md` yet, go back to `sdlc-qa` step 9. Lite: the next wave number (wave 2 after the first FAIL, `reviews/wave-2.md`), scoped to the failing ACs in `qa.md` `## Failures and follow-up`. Reviewed and stopped exactly like any other wave.

Not for: an unapproved plan or intent (go back to `sdlc-plan` or `sdlc-intent`). A QA failure with an unknown cause still comes here: use `sdlc-debug` inside the fix wave.

## Process

### Entry (once per session)

1. **Find the change.** `git branch --show-current`; never the default branch. Pick the `sdlc/<NNN>-<slug>/` folder whose `intent.md` names this branch.
2. **Entry check.** Full: `plan.md` must be `Status: approved`. Lite: `intent.md` must be `Status: approved` with `Path: lite` and an `## Acceptance criteria` section. Otherwise stop and say why.
3. **Pick the wave.** Next wave = the lowest wave number without a `reviews/wave-N.md` (built one after another, that is the count + 1). Lite has one wave: "Wave 1", covering every `AC-n` in `intent.md`, with proof commands taken from the project's real test/build/lint commands (plus one fix wave per QA FAIL). If commits for this wave exist without a review file, resume at step 10 instead of rebuilding; recover the base with the slug-scoped command in step 5. If `plan.md` says `Build mode: parallel` or any `<branch>-wave-*` branch or worktree exists, resume per "Resume" in `build-modes.md` before picking a wave.
4. **Clean tree.** `git status --short --untracked-files=no` must show no tracked changes apart from this change. Unrelated changes: stop and ask. Do not stash or commit them.

### Build mode (once per change)

Before the first wave (or when resuming without a recorded mode), propose a mode from the plan (wave count and size, `Depends on:`, `Files:` overlap) and let the human choose. Details, criteria and mechanics: `build-modes.md`.

- **inline**: you build each wave yourself (steps 5 to 14). Default: small plans, lite, 1 to 3 waves that depend on each other.
- **builder-agent**: per wave you dispatch a fresh builder subagent with `builder-prompt.md`; it does steps 6 to 9, you do the rest. Propose it for long plans (about 4 or more waves, or a big wave); allowed for lite.
- **parallel**: independent waves (by `Depends on:` and `Files:` in `plan.md`) run at the same time, each by its own builder in its own git worktree, merged back after review; one human stop per batch. Full path only, and only when the plan has 2 or more independent waves.

Full: record the choice as `Build mode: <mode>` after `Status:` in `plan.md`, committed alone as `docs(sdlc): build mode <slug>` (not a spec change, no re-approval; tell the human). Lite: say the mode in the conversation, record nothing. No subagent tool: inline only.

### Per wave

In builder-agent mode a builder subagent does steps 6 to 9 and you check its report first; in parallel mode follow the batch steps in `build-modes.md`, which reuse steps 5 to 14. Everything else below holds in every mode.

5. **Record the base.** Base = `HEAD` before the wave starts = the parent of the wave's first commit. Note `git rev-parse HEAD` now. To recover it later (resume, new session): `git log --reverse --fixed-strings --grep='(<slug>): wave N ' --format=%H <default-branch>..HEAD | head -n 1` gives the first wave commit; base is that SHA followed by `^`. Every wave commit message in steps 9 and 11 contains `(<slug>): wave N ` exactly, which keeps this deterministic. Parallel waves use the merge-base rule in `build-modes.md`.
6. **Implement via `sdlc-tdd`.** Follow the wave's `Order of work:` and touch the files in `Files:`. Every behaviour starts with a failing test. Unexpected failure or behaviour: use `sdlc-debug`, then back to `sdlc-tdd` for the fix.
7. **Run the feedback loop until green.** Run every `Proof:` command plus the project's full test, build and lint commands. Iterate until each matches its expected output. Keep the real output for the summary; never "should pass".
8. **Handle deviations.**
   - Implementation differs from `plan.md` (other files, order, approach): update the wave section in `plan.md` in the **same commit** as the deviating code, with a one-line reason.
   - The spec or intent seems wrong, or an AC cannot be met as written: **stop and propose** the change to the human. Never edit `spec.md`, `intent.md` or any acceptance criterion yourself. Resume only after re-approval (logged in `## Changes` by the owning skill's rules).
9. **Commit the wave.** One commit on the feature branch: `<type>(<slug>): wave N <deliverable>`, `<type>` from `intent.md`, `<deliverable>` from the wave heading (lite: a few words from the intent title). Bug fix: the failing test from `sdlc-tdd` is committed first as `<type>(<slug>): wave N failing test`, so it falls inside the wave range. Stage only this wave's paths. Never push.
10. **Dispatch the reviewer.** A fresh subagent using `reviewer-prompt.md`, given only: paths to `spec.md` and `plan.md` (lite: `intent.md`), the wave section text verbatim (lite: the synthetic Wave 1 text defined in `reviewer-prompt.md`), and `<base>..HEAD`. **Never** pass your reasoning, summary, self-assessment or test output, nor a builder subagent's report. The reviewer is read-only and returns a filled `review-template.md`.
11. **Fix loop (max 2 re-review rounds).** Fix Important findings via `sdlc-tdd` (builder modes: resume the same builder with the findings verbatim), run the feedback loop, commit as `fix(<slug>): wave N review`. Re-dispatch a fresh reviewer scoped to the fix commits plus the open findings verbatim. Minor and Nit: fix if cheap, otherwise record why not.
    - **An Important finding you believe is wrong is never dropped.** Keep it open, gather evidence (code, test output), and present it to the human at the stop. Only the human can decline an Important finding. Never send your rebuttal to a reviewer: it leaks builder reasoning.
    - After **2** re-review rounds with an Important finding still open: write and commit `reviews/wave-N.md` (step 12) with `Verdict: CHANGES_REQUESTED` and the open findings, then stop and escalate to the human.
12. **Write the review file.** Save `sdlc/<NNN>-<slug>/reviews/wave-N.md` from `review-template.md`: `Range:` covers the whole wave (base..last fix), `Verdict:` is the last round's, and `## Findings` is the union of all rounds, each marked `fixed in <sha>`, `open` or `declined-by-human`. `## Resolution` notes rounds, ranges and escalations. Commit it alone: `docs(sdlc): review wave N <slug>`. When the human accepts the wave with Important findings still open (at the stop or after an escalation), a follow-up `docs(sdlc): review wave N <slug> accepted` commit sets `Verdict: APPROVED`, adds `Accepted-by: human (<date>)` under it, and marks each declined finding `declined-by-human`.
13. **Recurring findings.** If a finding repeats one from an earlier wave (or the same mistake shows up twice), propose a one-line correction for the project's `CLAUDE.md` to the human. Propose, never edit it silently.
14. **STOP. Human go/no-go.** Show: wave delivered, ACs covered, proof output (short), verdict, open Minor/Nit, commits. Ask: **"Continue to wave N+1?"** (after the last wave: "Continue to QA?"). Wait for an explicit yes. This stop is never skipped, not even when the verdict is APPROVED and the next wave is obvious. Parallel mode stops once per batch, after every wave in it is reviewed and merged, listing each wave's verdict.

### After the last wave

15. Confirm every wave has a `reviews/wave-N.md` with `Verdict: APPROVED` (after an accepted escalation it also has `Accepted-by:`) and no `<branch>-wave-*` branches remain (`git branch --list '<branch>-wave-*'` is empty; otherwise resume per `build-modes.md`). Hand off to `sdlc-qa`.

## No subagent tool?

The review must still come from a fresh context. Ask the human to run the reviewer in a new session with the filled `reviewer-prompt.md`, or to review the range themselves, and paste the result back. Never review your own wave as a substitute, and never write `Verdict: APPROVED` yourself.

## Commits

- Feature branch only (parallel mode: the wave's own `<branch>-wave-N`, merged back). Per wave: one wave commit (a bug fix: failing-test commit first), zero or more `fix` commits, one review commit; parallel adds one `<type>(<slug>): merge wave N` merge commit. Once per change: `docs(sdlc): build mode <slug>` (full).
- `plan.md` deviations ride in the code commit that causes them.
- Stage explicit paths, never `git add -A`. Never push, open PRs or merge the feature branch; parallel mode merges only its own wave branches into it.

## Red flags

| Thought | Reality |
|---|---|
| "I'll do all waves, then review once" | One wave, one review, one human stop. |
| "I'll give the reviewer my summary to save time" | That makes it a rubber stamp. Paths, wave text, range only. |
| "The builder's report saves the reviewer time" | The report goes to you only, never to the reviewer. |
| "Builder says DONE, skip checking" | Check its commits, clean tree and pasted proof before review. |
| "The waves were independent, no need to stop" | One stop per batch, listing every wave's verdict. Never skipped. |
| "Merge conflict, keep my side" | Abort, stop and ask the human. Never drop either side's tests. |
| "I wrote it carefully, I can approve it" | The builder never approves. Separate reviewer. |
| "No subagent tool, I'll self-review" | Fresh session or the human. Never self-review. |
| "Approved, wave 2 is obvious, keep going" | Stop and ask. Every wave. |
| "Third fix round will get it" | Two rounds max, then escalate with open findings. |
| "The reviewer is wrong, I'll ignore it" | Keep it open, show the human your evidence. Only the human declines an Important. |
| "I'll explain to the reviewer why it's fine" | That leaks your reasoning. Evidence goes to the human. |
| "AC-2 is too strict, I'll tweak it" | Stop and propose. Never edit ACs or spec. |
| "I'll update plan.md later" | Same commit as the deviating code. |
| "This test is in the way, skip it" | Never weaken the bar. Ask the human. |
| "Tests passed earlier" | Run the proof now and paste it. |
| "Same mistake again, I'll just fix it" | Second time: propose a `CLAUDE.md` correction. |

## Hand-off

Every wave reviewed, no `<branch>-wave-*` branches left, and the human said go after the last one: invoke `sdlc-qa`. Say the folder, branch, wave count and final verdicts in one line.
