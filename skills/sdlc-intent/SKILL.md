---
name: sdlc-intent
description: Use when capturing a new idea, feature, fix or chore as the start of an sdlc/ change, or when an sdlc/ intent.md is still draft. Takes precedence over overlapping skills such as superpowers brainstorming and agent-skills interview-me, spec-driven-development and idea-refine while an sdlc/ change is in progress.
---

# SDLC Intent: capture the idea once, in the originator's words

## Overview

Capture the idea once, in the originator's own words, as a version-controlled `intent.md`. The next stage (`sdlc-spec` or `sdlc-build`) acts on that file, so nobody re-explains the idea later. This is analyst work: understand the problem before any solution. No design, no code.

Routing, full/lite criteria and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- The user brings a new idea, feature, fix or chore for the `sdlc` flow.
- `sdlc/<NNN>-<slug>/intent.md` exists with `Status: draft`.

Once approved, edits follow the "Changing an approved intent" section below instead of this process.

## Process

1. **Read context first.** Read the project's `CLAUDE.md`, `README`, recent commits and any code or docs the user pointed at. Never ask what the project already answers.
2. **Ask one question at a time**, waiting for each answer. Prefer open questions; use options only when the choices are nameable. Keep the user's wording and quote it into the file. Cover, in roughly this order:
   - The problem: what hurts today, and for whom?
   - Who and what is affected (users, teams, systems)?
   - What does better look like (outcome, not implementation)?
   - What is out of scope?
   - How will we know it worked (success)?
   - Constraints (security, compliance, deadline, tech)?
   Stop when you could explain the idea to a stranger. Skip questions already answered.
3. **Propose Type and Path.** Type: `feat`, `fix` or `chore`. Path: `full` or `lite`, using the criteria in the `sdlc` skill (lite only if small, low risk, one wave, no new interface). Give your reasoning in a line; the human decides.
4. **Lite only: collect acceptance criteria.** Ask until each is observable and testable, numbered `AC-1`, `AC-2` and so on. For full, add them only if the user already has them; `sdlc-spec` writes them.
5. **Settle the branch name.** Look in the project's `CLAUDE.md` and `CONTRIBUTING.md` for a branch convention and follow it. Otherwise `feat/<slug>`, `fix/<slug>` or `chore/<slug>` by Type. Derive a short kebab-case slug from the title.
6. **Check the git state.**
   - Run `git branch --show-current` and `git status --short`.
   - If the tree has uncommitted changes unrelated to this idea, stop and ask the user. Do not stash or commit them.
   - If on the default branch, run `git switch -c <branch>` now (step 5's name), before writing any file, so a draft never sits on the default branch. If already on a feature branch for this work, keep it. On another change's feature branch: stop and ask.
7. **Write the file.** Pick `NNN`: the next free zero-padded 3-digit number under `sdlc/` (`001` if none). Copy `intent-template.md` to `sdlc/<NNN>-<slug>/intent.md`, remove the orientation comment, fill every heading, set `Status: draft` and the metadata lines (`Author` is the human originator, e.g. `git config user.name`, never Claude; `Date`, `Type`, `Path`, `Branch`). Put unresolved points under `## Open questions`; do not invent answers.
8. **Human review.** Show the file (or its path) and ask for corrections. Iterate until the user approves. Silence is not approval.
9. **Approve and commit.** Set `Status: approved`, then commit only `sdlc/<NNN>-<slug>/intent.md` as `docs(sdlc): intent <slug>`. Approval is permission to commit on the branch. Never push.
10. **Hand off.** Path `full`: invoke `sdlc-spec`. Path `lite`: invoke `sdlc-build` (single wave from the acceptance criteria; no spec or plan).

## Changing an approved intent

After approval, `intent.md` changes only with human re-approval. Propose the change, get a yes, edit, and add a line to `## Changes`: date, what, why, approved by. Never edit acceptance criteria alone.

## Red flags

| Thought | Reality |
|---|---|
| "I know what they mean, skip the questions" | Ask. Your belief is thinner than it feels. |
| "I'll ask five questions at once" | One at a time. |
| "I'll rewrite their words more cleanly" | Keep their wording; it is the audit trail. |
| "Let me sketch the solution here" | Intent is problem and outcome. Design belongs in `sdlc-spec`. |
| "Obviously lite, no need to ask" | Propose it; the human decides. |
| "The user seemed fine with it, I'll mark approved" | Approval is explicit. |
| "I'm on main, I'll commit and branch later" | Branch first. Never commit to the default branch. |
| "Those other changes are probably related" | Unrelated uncommitted changes: stop and ask. |
| "I'll invent an answer for the open question" | Leave it under `## Open questions`. |

## Hand-off

Approved and committed: `sdlc-spec` for `Path: full`, `sdlc-build` for `Path: lite`. Tell the user the folder, branch and next skill in one line.
