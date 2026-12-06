---
name: sdlc-tdd
description: Use when implementing any feature, fixing any bug, changing behavior or refactoring, before writing production code.
---

# SDLC TDD: test first, watch it fail

## Overview

Write the test first. Watch it fail. Write the minimum code to pass. If you did not watch the test fail, you do not know it tests the right thing.

Violating the letter of these rules violates their spirit.

## When to use

- Any new behavior, bug fix, behavior change or refactor.
- Inside the sdlc flow: `sdlc-build` calls this skill for every task, and `sdlc-debug` hands the fix to it once the root cause is known.
- Standalone: works in any project, no sdlc artifacts needed.

Exceptions (ask the human first): throwaway prototypes, generated code, pure config files.

## The iron law

```
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```

Exception: behaviour-preserving refactors under existing green tests.

Wrote code before the test? Delete it and start over. Do not keep it as "reference", do not adapt it. Implement fresh from the test.

## Process

Repeat per behavior.

1. **RED: write one test.** One behavior, a name that states it, real code over mocks (see `writing-good-tests.md`).
2. **Verify RED: run it and watch it fail.** Mandatory. Confirm it fails (not errors), the message is the one you expected, and it fails because the feature is missing, not because of a typo. Passing immediately means you test existing behavior: fix the test, unless it is a deliberate guard for behavior that already holds (e.g. an acceptance criterion already met); then keep it and say so in your report.
3. **GREEN: write the minimum code that passes.** No extra options, no "while I'm here" improvements, no features the test does not ask for.
4. **Verify GREEN: run the project's whole suite, not just your test.** Your test passes, every other test passes, output has no new errors or warnings. Test fails: fix the code, never the test. Any failure the run shows, including one you did not cause, goes in your report by name.
5. **REFACTOR: only when green.** Remove duplication, improve names, extract helpers. Re-run after each step; stay green. Add no behavior.
6. **Next behavior:** back to step 1.

## Bug fixes

1. Reproduce the bug as a failing test and watch it fail for the reason reported.
2. Commit the failing test first (on the feature branch, never the default branch).
3. Fix the code. The test may not be edited during the fix. If you believe the test is wrong, stop and ask the human; with their OK, restart from step 1 with a new test.
4. Run the whole suite and show the output.

If you do not know the cause yet, use `sdlc-debug` first; it hands the fix back here.

## Definition of done

"Done" is pasted output, not a claim. Find the project's test, build and lint commands (project `CLAUDE.md`, `package.json`, `Makefile`, CI config), run all of them, and paste the real output into your report. "Should pass" and "looks right" are not evidence. If a command is unknown, ask. If the project has no such command (e.g. no lint), say so explicitly instead of skipping silently.

## Never weaken the bar

Never edit, delete, skip or disable (`.skip`, `xit`, `@Ignore`, ...) or weaken any existing test or assertion, lint rule or suppression (`eslint-disable`, `@ts-ignore`, ...), or coverage threshold to get green. A test you believe is wrong: stop and ask the human.

## Red flags

| Thought | Reality |
|---|---|
| "Too simple to test" | Simple code breaks. The test takes 30 seconds. |
| "I'll write tests after" | A test that passes immediately proves nothing. |
| "I already manually tested it" | Ad hoc is not repeatable and leaves no record. |
| "Deleting my code is wasteful" | Sunk cost. Unverified code is debt. |
| "Keep it as reference, write tests first" | You will adapt it. Delete means delete. |
| "I need to explore first" | Fine. Throw the exploration away, then start with a test. |
| "The test is hard to write" | The design is hard to use. Simplify the interface. |
| "The test is wrong, I'll tweak it to pass" | Stop and ask the human. Never tweak a test to make it pass. |
| "I'll skip/delete this failing test, it's unrelated" | Never. Stop and ask the human. |
| "I'll relax the assertion / add a suppression" | That lowers the bar. Fix the code or ask. |
| "Just this once" | That is the rationalization. |

All of these mean: delete the code, start over with a test.

## Before you report done

- [ ] Every new behavior has a test that you watched fail first
- [ ] Each failure was for the expected reason
- [ ] Minimal code, nothing beyond the tests
- [ ] Whole suite, build and lint output pasted
- [ ] Mocks only where unavoidable
- [ ] No existing test, assertion, lint rule or threshold weakened, skipped or deleted
- [ ] Bug fix: failing test committed first and unchanged since

Cannot tick every box? You skipped TDD. Start over.

## Hand-off

Inside sdlc: return to `sdlc-build` with the pasted output. Stuck on a failure you cannot explain: use `sdlc-debug`.

Adapted from superpowers by Jesse Vincent (MIT).
