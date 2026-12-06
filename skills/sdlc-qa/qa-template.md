# QA: <title>

Verdict: PASS|FAIL

<!--
Written by the main session from the QA agent's report, saved as sdlc/<NNN>-<slug>/qa.md.
Verdict is PASS only when every AC row is PASS. Evidence is pasted command output
(trimmed to the relevant lines, never invented) or a screenshot path. No evidence = FAIL.
Re-runs overwrite this file and cover all ACs. Delete this comment when filling in.
-->

Branch: <branch> at <sha>
Run: <date>, round <n>

| AC | Result | Evidence |
|---|---|---|
| AC-1 | PASS | `<command>` -> `<output lines>` |
| AC-2 | FAIL | <screenshot path or output showing the failure> |

## Project checks

- Tests: <pass/fail, output tail>
- Build: <pass/fail, output tail>
- Lint: <pass/fail, output tail>

## Failures and follow-up

<"none", or per failure: AC id, expected vs actual, and the next step (fix wave via sdlc-build,
sdlc-debug first if the cause is unknown, or a proposed spec change if the AC itself is wrong).>

## Extra observations

<Edge cases or concerns outside the ACs, or "none".>
