---
name: sdlc-docs
description: Use when an sdlc/ change on the full path has qa.md with Verdict PASS and no feature documentation yet, or when the human asks for docs on a lite change. Takes precedence over overlapping skills such as superpowers finishing-a-development-branch and agent-skills documentation-and-adrs while an sdlc/ change is in progress.
---

# SDLC Docs: document what was verified

## Overview

Institutional knowledge lives in files the team and the agent read. After QA passes, write the feature documentation: what it does, how to use it, its limits, and why it was built this way. Docs describe **verified behaviour only**, taken from `qa.md` and the code, never from the plan's intentions.

Routing and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- Full path, `qa.md` has `Verdict: PASS`, and no feature doc exists yet.
- Lite path: only when the human asks. Otherwise docs are skipped.

Not for: QA that is missing or FAIL (go to `sdlc-qa`).

## Process

1. **Find the change.** `git branch --show-current` (never the default branch), then the `sdlc/<NNN>-<slug>/` folder for it.
2. **Entry check.** `qa.md` must exist with `Verdict: PASS`, and the tree must be clean (`git status --short`). Otherwise stop and say why.
3. **Find the docs convention.** Look for an existing `docs/` layout, a docs index, or rules in `CLAUDE.md` / `CONTRIBUTING.md` / README. Follow what exists. Only if there is none, use `docs/features/<slug>.md`. Say which location you chose and why.
4. **Gather facts.** Read `intent.md`, `spec.md`, `plan.md`, `qa.md` and the code. Take behaviour, commands, options and limits from the code and the QA evidence. Anything you cannot confirm there is left out or marked "unverified"; never invent flags, defaults or examples. Run every command you put in the docs once and check the output matches what you write.
5. **Write the feature doc** from `feature-doc-template.md`: what it does, how to use or configure it, limitations, design decisions with relative links to the `sdlc/<NNN>-<slug>/` intent, spec and plan. Keep it short; link instead of copying.
6. **Update shared docs only where needed.** README or `CLAUDE.md`, and only if this change added or altered commands, setup steps or conventions. Keep `CLAUDE.md` short: one line per rule or command, no feature descriptions. Nothing changed there: leave both files untouched.
7. **Show the human** the diff (`git diff` plus the new file). Wait for explicit approval; apply requested edits.
8. **Commit** only the docs paths, on the feature branch: `docs(sdlc): feature docs <slug>`. Never push.

## Red flags

| Thought | Reality |
|---|---|
| "I'll document the plan, it's what we meant to build" | Document what QA verified. Differences go under Limitations. |
| "That flag probably exists" | Check the code or run it. Otherwise leave it out. |
| "I'll copy the spec into the doc" | Link to it. The doc is for users, not a restatement. |
| "Add a section to CLAUDE.md about the feature" | Only changed commands or conventions, one line each. |
| "The project has no docs folder, I'll invent a structure" | Default is `docs/features/<slug>.md`, nothing fancier. |
| "Docs are obvious, skip the approval" | The human approves before the commit. |
| "Lite change, write docs anyway" | Skipped unless the human asks. |

## Hand-off

Docs committed: tell the human in one line that the branch is ready (branch name, commit list from `git log --oneline` against the default branch). **Pushing, opening a PR and merging stay manual.** Do not run them, and do not offer to run them unprompted.
