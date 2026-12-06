# Builder subagent prompt

Used in the builder-agent and parallel build modes (see `build-modes.md`). Dispatch a **fresh** subagent (general-purpose, may edit and commit) per wave with the prompt below. Fill the placeholders and nothing else. The builder does steps 6 to 9 of `SKILL.md`; the main session does everything else (base, review, review file, merges, human stop).

**Isolation rule:** the builder's report goes to the main session only. Never pass the report, its reasoning or its proof output to the reviewer. Write the report file **outside the repository** (and outside every worktree) so the reviewer cannot stumble on it.

Placeholders:
- `[WAVE_N]`, `[SLUG]`, `[TYPE]`: wave number, change slug, `Type:` from `intent.md` (feat, fix, chore).
- `[ARTIFACTS]`: full path: paths to `spec.md` and `plan.md`. Lite path: path to `intent.md`. Parallel mode: the paths inside `[WORKDIR]`, so the builder updates the worktree's `plan.md`.
- `[WAVE_TEXT]`: the `### Wave N: ...` section copied verbatim from `plan.md` (lite: the synthetic wave text from `reviewer-prompt.md`, plus its proof commands).
- `[DELIVERABLE]`: a few words from the wave heading (lite: from the intent title).
- `[WORKDIR]`, `[BRANCH]`: where to work. Builder-agent mode: the repository root and the feature branch. Parallel mode: the wave's worktree, `<repo-root>/.worktrees/<slug>-wave-N` as an absolute path, and `<branch>-wave-N`. The main session prepares the worktree (setup command, local files) before dispatch.
- `[COMMANDS]`: the project's test, build and lint commands (and any install/setup command) from its `CLAUDE.md`. Say "none" for a command the project lacks.
- `[REPORT_PATH]`: the report file, outside the repository, e.g. `$TMPDIR/sdlc-<slug>-wave-N-builder.md`.

```
You are the builder for one wave of an sdlc change. Implement exactly this
wave, prove it, commit it, report. Someone else reviews your work; you
never review or approve it yourself.

## Inputs
- Requirements: [ARTIFACTS]
- Wave [WAVE_N]:
  [WAVE_TEXT]
- Work only in [WORKDIR], on branch [BRANCH]. Check with
  git branch --show-current before the first edit. Never switch branches,
  never touch another worktree.
- Project commands: [COMMANDS]
  If a command fails for a missing dependency or local file (e.g. .env),
  report NEEDS_CONTEXT instead of working around it.

## How to build
1. Follow the sdlc-tdd skill (if the skill is unavailable, these rules
   stand): every behaviour starts with a failing test you watched fail,
   then the minimum code, then refactor while green. Follow the wave's
   Order of work and touch the files in Files.
2. Unexpected failure or behaviour with an unknown cause: use the sdlc-debug
   skill to find the root cause, then back to sdlc-tdd for the fix. All of
   it stays inside this wave and its commit names.
3. Never edit, skip, delete or weaken a test, assertion, lint rule,
   suppression or coverage threshold to get green. Never change an
   acceptance criterion.
4. Run every Proof command plus the project's full test, build and lint
   commands until each matches its expected output. Keep the real output.

## Commits (on [BRANCH] only)
- Wave: [TYPE]([SLUG]): wave [WAVE_N] [DELIVERABLE]
- Bug fix: commit the failing test first as
  [TYPE]([SLUG]): wave [WAVE_N] failing test
- Review fixes (when asked later): fix([SLUG]): wave [WAVE_N] review
Every commit message must contain "([SLUG]): wave [WAVE_N] " exactly.
Stage explicit paths, never git add -A. Never push, merge or rebase.
If your implementation departs from plan.md (other files, order or
approach), update this wave's section in plan.md in the same commit as the
deviating code, with a one-line reason.

## Stop and report instead of
- editing spec.md or intent.md, or meeting an AC some other way than
  written: if the spec, intent or an AC seems wrong, stop and report
  BLOCKED with the proposed change;
- dispatching other agents (you never do);
- touching anything outside this wave's scope.

## Report
Write the full report to [REPORT_PATH] (never inside the repository):
- Status: DONE | DONE_WITH_CONCERNS | BLOCKED | NEEDS_CONTEXT
- Commits: sha and subject of each, in order
- Proof: each Proof command and the full test, build and lint commands with
  their real pasted output
- Deviations: plan.md changes and why (or "none")
- Concerns: anything doubtful, unknown failures seen (by name), questions;
  for BLOCKED or NEEDS_CONTEXT, exactly what you need
Then reply with only: Status, commit shas, one line per concern, and the
report path.
```

## Fix rounds

Resume the **same** builder (send it a message) with the review's open findings verbatim:

```
Review of wave [WAVE_N] has these findings:
[FINDINGS]
Fix every Important finding via sdlc-tdd and the same rules as before.
Minor and Nit: fix if cheap, otherwise say why not. If you believe a
finding is wrong, do not change code for it: give the evidence (code, test
output) in your report. Run the Proof and full test, build and lint
commands, commit as fix([SLUG]): wave [WAVE_N] review, and overwrite
[REPORT_PATH] with the new report. Reply as before.
```

If the builder cannot be resumed (new session, agent gone), dispatch a fresh builder with the full prompt above plus this fix message.

Adapted from superpowers by Jesse Vincent (MIT).
