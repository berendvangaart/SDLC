---
name: sdlc-debug
description: Use when hitting any bug, failing test, build break or unexpected behavior, before proposing or attempting a fix.
---

# SDLC Debug: root cause before fix

## Overview

Find the root cause before changing anything. Guessing and symptom patches waste time and create new bugs.

```
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

## When to use

- A test fails, a build breaks, behavior differs from expectation, an error appears.
- Especially under time pressure, when the fix looks "obvious", or when a previous fix did not work.
- Inside the sdlc flow, `sdlc-build` uses this when a task or reviewer finding exposes a failure. The fix itself then goes to `sdlc-tdd`.

## Process

Complete each phase before the next.

### 1. Reproduce and investigate

1. Read the whole error: message, full stack trace, line numbers, exit codes.
2. Reproduce it reliably with exact steps. Not reproducible: gather more data (logs, inputs, environment), do not guess.
3. Check what changed: `git diff`, recent commits, dependency or config changes.
4. Multi-component system (CI, build, service, database): add temporary logging at each boundary, run once, and see where the data goes wrong. Then dig into that component only.
5. Error deep in a call stack: trace backward to the origin of the bad value (see `root-cause-tracing.md`). Fix at the source, not where it surfaces.

### 2. Isolate

1. Find similar working code in the repo.
2. List every difference between working and broken, however small.
3. Shrink the failing case to the smallest input or setup that still fails.

### 3. Hypothesize and verify

1. State one hypothesis in writing: "The root cause is X because Y."
2. Test it with the smallest possible change or probe, one variable at a time.
3. Confirmed: go to phase 4. Refuted: form a new hypothesis from what you learned. Do not stack fixes on top of each other.
4. Do not know? Say "I don't understand X" and gather more evidence or ask. Do not pretend.

### 4. Hand the fix to `sdlc-tdd`

Inside an sdlc change: stop after phase 3, write the root cause down, and hand it to `sdlc-build`; phase 4 happens inside the wave under the wave commit names.

1. Write a failing test that reproduces the bug and watch it fail. Commit it first, on the feature branch, never the default branch.
2. The test may not be edited during the fix.
3. Make one fix that addresses the root cause. No bundled refactors.
4. Run the whole suite, build and lint. Paste the output. Remove temporary logging.

## Never weaken the bar

Never edit, delete, skip or disable (`.skip`, `xit`, `@Ignore`, ...) or weaken any existing test or assertion, lint rule or suppression (`eslint-disable`, `@ts-ignore`, ...), or coverage threshold to get green. A test you believe is wrong: stop and ask the human.

## Three failed fixes

Three fixes in a row did not work, or each fix reveals a new problem somewhere else: stop. This is an architecture problem, not a bug. Do not attempt fix four. Write down what you tried and learned, question whether the pattern is sound, and discuss with the human before continuing.

## Red flags

| Thought | Reality |
|---|---|
| "Quick fix now, investigate later" | Later never comes. Symptom fixes hide the bug. |
| "Just try changing X and see" | That is guessing. Form a hypothesis first. |
| "Add several changes, run the tests" | You cannot tell what worked. One variable at a time. |
| "I don't need a test for this" | An untested fix regresses. Use `sdlc-tdd`. |
| "It's probably X, let me fix that" | Probably is not verified. |
| "One more attempt" (after two) | Three failures means question the design. |
| "I'll skip/delete this failing test, it's unrelated" | Never. Stop and ask the human. |
| "I'll relax the assertion / add a suppression" | That hides the bug. Fix the root cause or ask. |
| "The test is flaky" | Flaky means a real race or state leak. Investigate. |

## Hand-off

Root cause confirmed: continue in `sdlc-tdd` for the failing test and fix. Inside an sdlc change, stop after phase 3 and return to `sdlc-build` with the written root cause; the test and fix are committed inside the wave.

Adapted from superpowers by Jesse Vincent (MIT).
