---
name: sdlc-plan
description: Use when an sdlc/ change has an approved spec.md and no approved plan.md, or when plan.md is still draft and needs waves, files, order of work and proof written. Takes precedence over overlapping skills such as superpowers writing-plans and agent-skills planning-and-task-breakdown while an sdlc/ change is in progress.
---

# SDLC Plan: waves an engineer can build from alone

## Overview

Nothing is implemented without an accepted plan. Work in plan mode: read the codebase, change nothing. Produce `plan.md`: waves, each an independently working and verifiable deliverable, naming the files that change, the order of work, and the tests or commands that prove it. Then interrogate it. The bar: an engineer who never saw the conversation could implement from `plan.md` and `spec.md` alone.

Routing, full/lite and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- `sdlc/<NNN>-<slug>/spec.md` has `Status: approved`, and `plan.md` is missing or draft.

Not for: `Path: lite` (single wave, no plan), or an unapproved spec (go back to `sdlc-spec`).

## Process

1. **Entry check.** Read `intent.md` and `spec.md`. Stop and say why unless `spec.md` is `Status: approved`. If `plan.md` exists with `Status: approved`, stop: the plan is done, hand off to `sdlc-build`.
2. **Explore read-only.** Read the files the design touches, their callers, existing tests and the project `CLAUDE.md`. Find the project's real commands (build, test, lint) and their expected output. Edit nothing, create nothing yet.
3. **Cut waves.** Copy `plan-template.md` to `sdlc/<NNN>-<slug>/plan.md`, remove the orientation comment, link the spec, set `Status: draft`. Each `### Wave N: <deliverable>` must:
   - leave the system working and verifiable on its own, with no dependence on a later wave;
   - state `Delivers:`, `Covers: AC-x, …`, `Depends on:` (`none`, or the earlier waves it needs, e.g. `Wave 1, Wave 2`), `Files:` (path, create or modify, what), `Order of work:` (tests first, per `sdlc-tdd`), `Risks:`, and `Proof:`;
   - be small enough for one reviewer pass.

   `Depends on:` lets `sdlc-build` run waves in parallel: two waves are independent only if neither depends on the other, directly or through other waves, and their `Files:` lists share no path. Write `none` only when the wave truly builds and passes its proof without the others; when unsure, name the dependency.
4. **Write the proof.** `Proof:` is exact commands with expected output, taken from the project's `CLAUDE.md` commands where present. No "run the tests" and no "verify it works".
5. **Check coverage.** Every `AC-n` in `spec.md` is covered by at least one wave. An AC that no wave covers is a planning gap: fix the waves. A problem with the spec itself (an AC that is untestable, contradictory or missing for a need in the intent, or any other spec gap): stop and go back to `sdlc-spec` (human re-approval, logged in `## Changes`). The planner never edits `spec.md` or ACs and never drops an AC.
6. **Interrogate the plan.** Fill `## Risks and what could break` (existing behaviour, callers, data, performance; name the riskiest wave and why) and `## Alternatives rejected` (options considered and the reason). Ask yourself, and write down: what breaks if wave 2 is never built? Which step is most likely to be wrong?
7. **Cold-read test.** Reread as someone who never saw the conversation. Fix every spot that needs unstated context: unnamed files, "as discussed", undefined terms, missing order. Repeat until none remain.
8. **Human review.** Show the plan, highlight the riskiest wave, the rejected alternatives and which waves are independent. Iterate to explicit approval. Silence is not approval.
9. **Approve and commit.** On explicit approval, set `Status: approved` (it is written as `draft` until then), then commit only `plan.md` as `docs(sdlc): plan <slug>` on the feature branch. First confirm no orientation HTML comment remains in the file. Never push.
10. **Hand off** to `sdlc-build`, starting at wave 1.

## After approval

`plan.md` is later checked against the diff. When implementation departs from it, `sdlc-build` updates `plan.md` in the same commit as the deviating code. `spec.md` changes only with human re-approval, logged in `## Changes`.

## Red flags

| Thought | Reality |
|---|---|
| "Spec is nearly approved, start planning" | Entry check fails until approved. |
| "I'll try the code to see how it fits" | Plan mode: read only. |
| "Wave 1 is scaffolding, wave 2 makes it work" | Each wave works and is verifiable alone. |
| "Proof: run the tests" | Exact command and expected output. |
| "AC-4 is obvious, no wave needs to cover it" | Every AC is covered by a wave. |
| "No risks, it's simple" | Name the riskiest wave anyway. |
| "This AC is untestable, I'll drop or reword it" | Never edit the spec or ACs while planning. Back to `sdlc-spec`, human re-approves, logged in `## Changes`. |
| "The builder was in this chat, they know" | Cold-read test: assume no context. |
| "I'll skip alternatives" | Record what was rejected and why. |

## Hand-off

Approved and committed: invoke `sdlc-build` for wave 1. Say the folder, branch and wave count in one line.
