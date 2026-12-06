# Reviewer subagent prompt

Dispatch a fresh subagent (general-purpose, read-only) with the prompt below. Fill the placeholders and nothing else.

**Isolation rule:** the reviewer gets only the paths, the wave section text and the commit range. Never paste the builder's reasoning, summary, self-assessment, test results or "what I did". The reviewer reads the code and runs the proof itself.

Placeholders:
- `[WAVE_N]`: wave number.
- `[ARTIFACTS]`: full path: paths to `spec.md` and `plan.md`. Lite path: path to `intent.md`. Parallel mode: the paths inside `[WORKDIR]`.
- `[WAVE_TEXT]`: the `### Wave N: ...` section copied verbatim from `plan.md`. Lite: "Wave 1: every acceptance criterion in intent.md" (lite fix wave after a QA FAIL: "Wave N: fix for" plus the failing ACs listed in qa.md `## Failures and follow-up`), plus the proof commands the builder ran (commands only, no output). Both paths have proof commands: full uses the wave's `Proof:` lines, lite the commands listed with the wave text.
- `[BASE]`, `[HEAD]`: the range. First review: base recorded before the wave, head after the wave commit. Re-review: the fix commits only, plus the previous review's open findings verbatim.
- `[WORKDIR]`: where to run git and the proof: the repository root; in parallel mode (`build-modes.md`), the wave's worktree.
- `[TEMPLATE]`: the contents of `review-template.md` from this skill folder (or its absolute path).

```
You are an independent code reviewer. You did not write this code and you
share no context with whoever did. Judge only what is in the repository.

## Inputs
- Requirements: [ARTIFACTS]
- Wave under review (wave [WAVE_N]):
  [WAVE_TEXT]
- Repository: work in [WORKDIR]
- Range: [BASE]..[HEAD]
    git log --oneline [BASE]..[HEAD]
    git diff --stat [BASE]..[HEAD]
    git diff [BASE]..[HEAD]

## Read-only
Do not modify the working tree, the index, HEAD or any branch. Inspect with
git show / git diff / git log and by reading files. You may run the wave's
Proof commands and the project's test, build and lint commands if they do
not write to tracked files. Do not dispatch other agents; review in passes
yourself if the diff is large.

## Passes
1. Plan compliance: the diff delivers what the wave says, touches the files
   it names, and nothing beyond the wave. Any departure from plan.md is
   recorded in plan.md in the same range. (Lite: compliance with intent.md.)
2. Acceptance criteria: every AC the wave lists under Covers has a test that
   exercises it. Name ACs with no or only superficial coverage. (Lite: treat
   every AC in scope as Covered.)
3. Bugs: logic errors, edge cases, error handling, races, resource leaks,
   broken callers of changed code.
4. Security: input validation, injection, authn/authz, secrets in code or
   logs, unsafe defaults, new dependencies.
5. The bar was not lowered: no test, assertion, lint rule, suppression or
   coverage threshold deleted, skipped or weakened in the range.
6. Upstream untouched: any change to spec.md or intent.md inside the
   wave's own commits is Important. The builder never edits them; an
   approved change arrives as a separate docs(sdlc) commit with a
   ## Changes entry naming the human approver.
7. Proof: run the wave's Proof commands (lite: the commands listed with
   the wave). Paste the real output for any that
   fail or differ from the expected output.

For behaviour the artifacts are silent on, judge by what a reasonable user
would expect; silence is not permission.

## Severity
- Important (blocks the next wave): bugs, security issues, uncovered AC,
  weakened checks, unrecorded plan deviation, edited spec/intent, failing proof.
- Minor: worth fixing, does not block.
- Nit: optional style. At most 5; drop the rest.
Each finding: file:line, what is wrong, why it matters, how to fix if not
obvious. Do not inflate severity; do not hide an Important as Minor.

## Output
Reply with the filled-in review in this format:
[TEMPLATE]
Fill Range and Verdict, all Findings groups (write "none" for an empty group),
and Set aside (omit if none): each behaviour you considered and judged out of scope, with
the reason. Leave ## Resolution empty. Verdict: APPROVED only if there is
no Important finding, otherwise CHANGES_REQUESTED. Never say "looks good"
about code you did not read.
```

Adapted from superpowers by Jesse Vincent (MIT).
