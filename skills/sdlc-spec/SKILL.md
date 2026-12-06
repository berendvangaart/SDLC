---
name: sdlc-spec
description: Use when an sdlc/ change has an approved intent.md with Path full and no approved spec.md, or when spec.md is still draft and needs requirements, design and acceptance criteria written. Takes precedence over overlapping skills such as agent-skills spec-driven-development and superpowers brainstorming while an sdlc/ change is in progress.
---

# SDLC Spec: requirements and design in one session

## Overview

Turn the approved `intent.md` into one `spec.md`: requirements, acceptance criteria and design together. The project's policies (project skills, `CLAUDE.md`, conventions) are applied as constraints while the spec is written, not discovered in a review weeks later. The agent writes and flags; the human reviews and decides, and does not write it.

Routing, full/lite and the never-skipped gates live in the `sdlc` skill. Do not duplicate or contradict them.

## When to use

- `sdlc/<NNN>-<slug>/intent.md` has `Status: approved` and `Path: full`, and `spec.md` is missing or `Status: draft`.

Not for: `Path: lite` (it skips the spec and goes to `sdlc-build`), or changes to an approved spec (see Changing an approved spec).

## Process

1. **Entry check.** Read `intent.md`. Stop and say why unless `Status: approved` and `Path: full`. Draft goes back to `sdlc-intent`; lite goes to `sdlc-build`.
2. **Read the codebase and the policies.** Read the code the intent affects, the project `CLAUDE.md`, `CONTRIBUTING.md`, project-level skills and existing conventions. Read only; change nothing. Note each policy that constrains this change.
3. **Find the concerns.** List contradicting policies (two rules that cannot both hold, or a rule against the intent), risks and unknowns. Do this before drafting requirements.
4. **Draft the spec.** Copy `spec-template.md` to `sdlc/<NNN>-<slug>/spec.md`, remove the orientation comment, set the `Intent:` link and `Status: draft`. Fill every heading, in this order:
   - `## Flagged concerns` first: concern, source policy, proposed resolution.
   - `## Requirements`, shaped by the policies from step 2.
   - `## Acceptance criteria`: `AC-1`, `AC-2`, and so on. Each is observable and testable by a command or a visible result. Keep numbers from the intent if it had any.
   - `## Design`: components, interfaces, data, decisions and why; reuse existing patterns by name.
   - `## Open questions`: every question in `intent.md` is marked `answered:` (with basis) or `carried:` (with owner). None may vanish.
5. **Self-check.** Each AC is testable, none is vague ("fast", "works well"). Each intent outcome maps to at least one AC. No requirement breaks a policy that is not flagged.
6. **Human review: concerns first.** Walk the human through each flagged concern one at a time and record the decision in the spec (resolve the requirement, or mark it as an accepted risk). Then show the whole spec. Iterate until explicit approval. Silence is not approval.
7. **Approve and commit.** Set `Status: approved`, then commit only `spec.md` as `docs(sdlc): spec <slug>` on the feature branch. First confirm no orientation HTML comment remains in the file. Approval is permission to commit. Never push.
8. **Hand off** to `sdlc-plan`. Say the folder, branch and next skill in one line.

## Changing an approved spec

After approval, `spec.md` changes only with human re-approval. Propose the change, get a yes, edit, and log a line in `## Changes`: date, what, why, approved by. Never edit acceptance criteria alone to get green.

## Red flags

| Thought | Reality |
|---|---|
| "Intent is still draft but it's clear enough" | Entry check fails. Back to `sdlc-intent`. |
| "I'll check policies at review time" | Apply them while writing; flag contradictions first. |
| "No concerns, nothing to flag" | Look again at `CLAUDE.md`, skills and conventions before writing "None found". |
| "AC: it should be fast and reliable" | Not testable. Give a command and expected result. |
| "That open question can be dropped" | Answer it or carry it, with an owner. |
| "The human can write the spec, I'll outline" | The agent writes; the human reviews. |
| "I'll start planning files and steps here" | Waves and files belong in `sdlc-plan`. |
| "Approved verbally, I'll edit the spec later" | Edit and log it in `## Changes`, with re-approval. |
| "I'll push so they can read it" | Never push. |

## Hand-off

Approved and committed: invoke `sdlc-plan`.
