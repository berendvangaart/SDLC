---
name: sdlc-qa
description: Use when every wave of an sdlc/ change has an APPROVED review and the change needs acceptance, or when re-running QA after a fix wave on an sdlc/ change. Takes precedence over overlapping skills such as superpowers verification-before-completion and finishing-a-development-branch and agent-skills browser-testing-with-devtools while an sdlc/ change is in progress.
---

# SDLC QA: every AC, real evidence, a separate verifier

## Overview

QA checks the delivered change against every acceptance criterion (`AC-n`) and records PASS or FAIL with pasted evidence. A **separate QA subagent** with fresh context does the checking, so its verdict is not coloured by the assumptions that produced the code. The QA agent only reports. It fixes nothing and changes nothing in the tree.

"Done" means literal toolchain output or a screenshot path. No evidence means FAIL.

Routing and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- Every wave has `reviews/wave-N.md` with `Verdict: APPROVED` (after an accepted escalation it also has `Accepted-by:`; see `sdlc-build` step 12), and `qa.md` is missing or has `Verdict: FAIL` after a fix wave.
- Full and lite paths both run QA. Lite has one wave and takes its ACs from `intent.md`.

Not for: unreviewed waves (back to `sdlc-build`), A failure with an unknown cause still gets a fix wave here: `sdlc-build` uses `sdlc-debug` inside it.

## Process

### Entry

1. **Find the change.** `git branch --show-current` (never the default branch), then the `sdlc/<NNN>-<slug>/` folder whose `intent.md` names it.
2. **Entry check.** Count waves (lite: 1, plus one fix wave per earlier QA FAIL) and confirm each has an APPROVED `reviews/wave-N.md` and no `<branch>-wave-*` branches remain (`git branch --list '<branch>-wave-*'` is empty). Missing, or a wave branch left: stop and say which (a wave branch goes back to `sdlc-build` to resume).
3. **Clean tree.** `git status --short --untracked-files=no` must show no tracked changes. Unrelated changes: stop and ask.
4. **Collect the inputs** (paths and text only, nothing else):
   - ACs: `## Acceptance criteria` of `spec.md` (lite: `intent.md`), verbatim.
   - How to run the project: the commands in the project's `CLAUDE.md` (or README), plus every `Proof:` line from `plan.md` (lite: none, use the project's real test/build commands).
   - The branch name and `git rev-parse HEAD`.

### Verify

5. **Dispatch the QA agent.** Fresh subagent using `qa-agent-prompt.md`, with only the inputs from step 4. **Never** pass the builder's reasoning, summary, test output, review findings or "what changed". The agent reads the code and runs real checks itself.
6. **Receive the report.** One row per AC: PASS or FAIL, with pasted evidence (command plus its output, or a screenshot path). Check it yourself:
   - An AC without evidence, or with evidence that does not exercise the AC (a unit test name where behaviour in the running app was required): mark FAIL or send the agent back for that AC. Never grant PASS on a claim.
   - The agent changed tracked files (`git status --short --untracked-files=no` not clean, `git diff` non-empty): discard the run, restore only what the agent touched, and re-dispatch.
7. **Write `qa.md`** from the report using `qa-template.md`: title, `Verdict: PASS` only if every AC is PASS, the table, and `## Failures and follow-up`. Copy the agent's evidence; do not summarise it away.

### Outcomes

8. **All PASS.** Show the human `qa.md` (table plus the key evidence). Wait for explicit acceptance. Then commit it alone on the feature branch: `docs(sdlc): qa <slug>`. Never push.
9. **Any FAIL.** Write `qa.md` with `Verdict: FAIL` and list each failure with the expected and actual result. Do not fix inline. Commit the FAIL `qa.md` alone first, `docs(sdlc): qa <slug> (FAIL)`, so the tree is clean. Then run a **fix wave** through `sdlc-build`, which uses `sdlc-debug` inside the fix wave when the cause is unknown. The fix wave is the next wave number. Full: add `### Wave N: Fix <short>` to `plan.md` as the last wave under `## Waves` (`Covers:` the failing ACs, `Proof:` their checks), show it to the human, and on approval commit it alone as `docs(sdlc): plan fix wave <slug>` before building. Lite: the next wave number (wave 2 after the first FAIL), scoped to the failing ACs in `## Failures and follow-up`; no `plan.md` needed. It gets its own separate reviewer and human stop like any wave. Then **re-run QA on all ACs**, not only the failed ones, since a fix can break another AC. Overwrite `qa.md` with the new run and commit it again (`docs(sdlc): qa <slug>` on PASS, `(FAIL)` otherwise); the git history keeps the earlier one.
10. **An AC looks wrong** (untestable, contradicts the intent, impossible as written): stop. Never edit ACs. Propose a change to the owning artifact (`spec.md`, or `intent.md` on lite) to the human (re-approval, logged under `## Changes` by `sdlc-spec`, or by `sdlc-intent`'s "Changing an approved intent" on lite). Resume QA after re-approval.

## UI changes

For anything with a user interface the agent runs the app and closes the loop visually: browser or screenshot tool, compare against the mock or the AC wording, and save screenshots outside the repo (a scratch directory), reporting the path. Two or three rounds of looking are normal. A UI AC with no screenshot or DOM evidence is FAIL. No browser tool available: say so in the report and mark those ACs FAIL (could not verify), then ask the human whether to verify them manually.

## No subagent tool?

Verification must still come from a fresh context. Ask the human to run `qa-agent-prompt.md` (filled in) in a new session, or to verify the ACs themselves, and paste the result back. Never self-verify as a substitute, and never write `Verdict: PASS` yourself.

## Red flags

| Thought | Reality |
|---|---|
| "The reviewer approved every wave, QA is a formality" | Review checks the diff. QA checks the behaviour against every AC. |
| "I'll tell the QA agent what changed to save time" | That biases it. ACs, how to run, branch. Nothing else. |
| "Tests pass, so all ACs pass" | Each AC needs its own evidence. Passing tests may not cover it. |
| "The agent says it works" | No pasted output or screenshot path, no PASS. |
| "Small fix, I'll patch it right here" | The QA agent never fixes. FAIL goes to a reviewed fix wave. |
| "Only AC-3 failed, I'll re-check just AC-3" | Re-run all ACs after a fix. |
| "AC-2 is too strict, I'll loosen it" | Stop and propose a change to `spec.md` (lite: `intent.md`). Never edit ACs. |
| "No subagent tool, I'll verify myself" | Fresh session or the human. Never self-verify. |
| "No browser tool, the UI is probably fine" | FAIL (could not verify) until a human or a tool confirms. |
| "Commit qa.md before the human looks" | Human accepts first. |

## Hand-off

`qa.md` accepted and committed with `Verdict: PASS`: full path, invoke `sdlc-docs`. Lite path: say the change is done, docs are skipped unless the human asks, and pushing, a PR and merging stay manual.
