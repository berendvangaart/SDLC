# Build modes

How `sdlc-build` runs the waves. Choose once per change (the "Build mode" section of `SKILL.md`). Every mode keeps the same gates: a separate reviewer per wave given only paths, wave text and range; at most 2 re-review rounds then escalation; the human stop is never skipped.

## Choosing

| Mode | Who builds | Propose when |
|---|---|---|
| `inline` | The main session, as in `SKILL.md` steps 5 to 14 | Default: small plans, lite changes, 1 to 3 waves that depend on each other (a bug fix, a small endpoint change). |
| `builder-agent` | A fresh builder subagent per wave (`builder-prompt.md`); the main session orchestrates | Long plans: about 4 or more waves, or any big wave (a feature touching many modules). About the same speed; keeps the main session's context small so late waves get the same care. Allowed for lite. |
| `parallel` | One builder subagent per independent wave, each in its own git worktree, up to 3 at once | Full path only, and only when the plan has 2 or more independent waves: clearly separate parts with no shared files (a backend endpoint, a separate UI panel, a migration script). Faster wall-clock; one human stop per batch. |

**Independent waves.** Two waves are independent only if neither depends on the other, directly or transitively, through their `Depends on:` fields, and their `Files:` lists share no path. A wave without `Depends on:` (an older plan, or a QA fix wave) depends on every earlier wave, so it always runs alone.

Propose one mode from the plan (number and size of waves, `Depends on:`, overlap in `Files:`) with a one-line reason, list the alternatives with their caveats (the human's review time does not shrink; a merge conflict stops and asks; more agents use more tokens), and wait for the human's choice. Then:
- Full: add `Build mode: inline|builder-agent|parallel` as the line after `Status:` in `plan.md` and commit it alone as `docs(sdlc): build mode <slug>` before recording the first wave's base. This is not a spec or AC change: no re-approval, just tell the human. A later switch (the human may change the mode at any stop) is recorded the same way.
- Lite: no plan, record nothing. State the mode in the conversation.

**No subagent tool:** `builder-agent` and `parallel` are unavailable. Build `inline`, and follow the existing "No subagent tool?" rule for the review.

## Builder-agent mode

Per wave, the main session:
1. Records the base (step 5) on the feature branch.
2. Dispatches a **fresh** builder with `builder-prompt.md`: `[WORKDIR]` = the repository root, `[BRANCH]` = the feature branch, `[REPORT_PATH]` outside the repository. The builder does steps 6 to 9.
3. Reads the short reply and, when needed, the report file. Then checks: `git status --short --untracked-files=no` is clean, the new commits contain `(<slug>): wave N ` exactly, and the pasted proof matches each expected output.
   - `DONE`: go to review.
   - `DONE_WITH_CONCERNS`: a concern about correctness or scope is resolved first (resume the builder, or ask the human); other concerns go to review and are shown at the stop.
   - `NEEDS_CONTEXT`: answer from the artifacts and the codebase and resume the builder. A question only the human can answer: ask the human.
   - `BLOCKED`: a spec, intent or AC problem goes to step 8 (stop and propose to the human). Anything else: give context and resume, or ask the human.
4. Dispatches the reviewer exactly as in step 10. **Never** pass the builder's report, reasoning or proof output.
5. Fix loop (step 11): resumes the **same** builder with the open findings verbatim (the "Fix rounds" message in `builder-prompt.md`), checks its report as in 3, then re-dispatches a fresh reviewer. A finding the builder argues is wrong stays open; its evidence goes to the human at the stop, never to the reviewer.
6. Writes and commits `reviews/wave-N.md` (step 12), handles recurring findings (step 13) and stops for the human (step 14).

Resume (new session): wave commits without a review file go straight to step 10 as today. A wave half-built with uncommitted changes fails the clean-tree check: ask the human.

## Parallel mode

### Batch

A batch is every wave that is not built yet (no `reviews/wave-N.md`), whose `Depends on:` waves all have a review file with `Verdict: APPROVED` and are merged, and that is independent of every wave already picked for the batch. Pick in wave-number order and stop at 3. A batch of one wave runs as builder-agent mode on the feature branch, without a worktree.

### Per batch

1. **Clean tree** on the feature branch (step 4). Note `<branch>` = `git branch --show-current` and `<repo>` = the repository folder name.
2. **Worktree per wave**, all from the same feature-branch HEAD:
   `git worktree add ../<repo>-wave-N -b <branch>-wave-N`
   The base of wave N is that HEAD (record it; recovery below).
3. **Dispatch the builders**, one fresh builder per wave, all at once: `[WORKDIR]` = `../<repo>-wave-N` as an absolute path, `[BRANCH]` = `<branch>-wave-N`, a separate `[REPORT_PATH]` per wave outside every worktree. Check each report as in builder-agent mode step 3, running `git status` inside that worktree.
4. **Review each wave separately** (step 10), range `<base>..<branch>-wave-N`, with `[WORKDIR]` in `reviewer-prompt.md` set to that wave's worktree so the reviewer runs the proof against the wave's own tree. Fix rounds resume that wave's builder in its worktree (step 11). Escalation rules are unchanged, except that an escalated wave does not halt the batch: the other waves finish, and the escalation is shown at the batch stop.
5. **Write each review file on the feature branch** (step 12), in wave-number order: `sdlc/<NNN>-<slug>/reviews/wave-N.md`, committed alone as `docs(sdlc): review wave N <slug>`. `Range:` is `<base>..<last commit on <branch>-wave-N>`; those SHAs survive the merge.
6. **Merge**, in wave-number order, every wave whose review file says `Verdict: APPROVED` (a wave the human accepts after escalation is merged after its `accepted` commit, followed by steps 7 and 8):
   `git merge --no-ff <branch>-wave-N -m "<type>(<slug>): merge wave N"`
   On a conflict: `git merge --abort`, stop and ask the human. Never resolve it by dropping either side's changes or tests.
7. **Re-run the full test suite** (plus build and lint) on the feature branch after the batch's merges and paste the output. Failing: stop and report to the human. The failure is handled as a fix wave (full: appended to `plan.md` like a QA fix wave, approved by the human, committed alone as `docs(sdlc): plan fix wave <slug>`).
8. **Clean up** each merged wave: `git worktree remove ../<repo>-wave-N` then `git branch -d <branch>-wave-N`. Keep the worktree and branch of a wave not merged yet (escalated, awaiting the human).
9. **STOP once per batch.** Show per wave: deliverable, ACs covered, short proof, verdict, open Minor/Nit, commits; then the merge commits and the suite output. Ask **"Continue to the next batch (waves X, Y)?"** (after the last: "Continue to QA?"). Wait for an explicit yes. Never skipped.

### Base recovery for parallel waves

The base of a parallel wave N is the commit its worktree branched from. The rule, deterministic in both states:
- **Before the merge** (branch `<branch>-wave-N` exists): `git merge-base <branch> <branch>-wave-N`.
- **After the merge:** `M=$(git log -n 1 --basic-regexp --grep='(<slug>): merge wave N$' --format=%H <default-branch>..HEAD)` (`(` is literal in a basic regex, `$` stops wave 1 matching wave 10), then base = `git merge-base $M^1 $M^2`.

Wave commits keep the `(<slug>): wave N ` naming, so the step 5 search still finds them; for parallel waves use the rule above.

### Resume (new session)

Run `git worktree list` and `git branch --list '<branch>-wave-*'`. For each remaining wave branch: no wave commits yet, dispatch a fresh builder there; wave commits and no review file, review it (step 10); review file `CHANGES_REQUESTED`, wait for the human; review file `APPROVED`, merge it (step 6) and continue at step 7. Then form the next batch.

### Notes

- `plan.md` deviations are committed on the wave branch, in that wave's own section; they merge cleanly unless two waves edit the same lines (a conflict: stop and ask).
- A QA fix wave has no `Depends on:`, so it runs alone, as a normal wave.
- Pushing, opening PRs and merging the feature branch stay with the human. Parallel mode merges only its own wave branches into the feature branch.
