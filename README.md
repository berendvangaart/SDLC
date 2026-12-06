# sdlc-* skills

Claude Code skills that take a change from idea to a reviewed, tested and
documented feature. Each step writes a markdown file to the repo, the next
step reads it, and you approve every step before it moves on. Based on
Anthropic's *The AI-Native SDLC Playbook*.

## The flow

![The sdlc flow: idea, intent, spec, plan, build and review per wave, QA, docs, with your approval between steps](docs/flow.svg)

- **Full path** for features: intent → spec → plan → waves → QA → docs.
- **Lite path** for small, low-risk changes: intent with acceptance criteria →
  one wave → QA. Claude proposes the path; you decide.
- A QA failure becomes a fix wave, reviewed like any other, and QA then re-runs
  every acceptance criterion.

## The skills

| Skill | Does |
|---|---|
| `sdlc` | Entry point. Finds the change, says where it stands, starts the next skill. |
| `sdlc-intent` | Asks one question at a time and writes `intent.md`: problem, outcome, users, constraints, open questions. Creates the branch. |
| `sdlc-spec` | Writes `spec.md`: requirements and design, concerns flagged first, numbered testable acceptance criteria (`AC-1`, …). |
| `sdlc-plan` | Writes `plan.md`: waves, each a working deliverable with files, risks, covered ACs and exact proof commands. |
| `sdlc-build` | Builds one wave with `sdlc-tdd`, has a separate agent review it, then stops for your go-ahead. You pick the build mode (see below). |
| `sdlc-tdd` | Red, green, refactor. Bug fixes commit a failing test first. Never weakens a test to get green. |
| `sdlc-debug` | Finds the root cause before any fix. |
| `sdlc-qa` | A separate agent checks every acceptance criterion with real output or screenshots and writes `qa.md`. |
| `sdlc-docs` | Documents the verified feature (default `docs/features/<slug>.md`). |

`sdlc-tdd` and `sdlc-debug` also work on their own, outside the flow.

## Build modes

`sdlc-build` proposes a mode from the plan (number and size of waves, each
wave's `Depends on:`, overlap in `Files:`) and you choose. On the full path the
choice is recorded in `plan.md` as `Build mode:`.

| Mode | Speed | Use when |
|---|---|---|
| Inline | Same as before. The main session builds each wave. | Small plans, lite changes, 1 to 3 waves that depend on each other. E.g. a bug fix, a small endpoint change. |
| Builder agent per wave | About the same: each agent reads spec, plan and code first. Keeps the main session's context small, so late waves get the same care. | Long plans (about 4 or more waves, or big waves). E.g. a feature touching many modules. |
| Parallel waves | Faster wall-clock when waves are independent: up to 3 at once, each in its own git worktree, reviewed separately, then merged back. One stop per batch. | The plan has clearly separate parts with no shared files, and they are a meaningful share of the work (otherwise builder agent). E.g. a backend endpoint, a separate UI panel and a migration script. |

Caveats:

- Your review time does not shrink: every wave still gets its own review and
  you still decide at every stop.
- A merge conflict between parallel waves stops and asks you; it is never
  resolved by dropping either side.
- More agents use more tokens.
- Parallel test runs can clash on shared ports or databases.

## Rules the skills follow

- You approve `intent.md` (and `spec.md`, `plan.md` on the full path) before
  anything is built.
- The agent that wrote the code never reviews it: each wave and QA get a
  separate agent that sees the files and the diff, not the builder's reasoning.
- "Done" means pasted test, build or QA output.
- Approved acceptance criteria only change with your re-approval, logged in
  `## Changes`.
- You decide after every wave (in parallel mode, every batch) whether to go on.
- Work happens on a branch (the project's convention, else `feat/`, `fix/` or
  `chore/<slug>`). Approval is permission to commit there. Pushing and merging
  the branch stay with you; parallel mode only merges its own wave branches
  into it.

Each change gets its own folder in your project:

```
sdlc/001-claim-status/
  intent.md  spec.md  plan.md  reviews/wave-1.md  qa.md
```

## Using them

Copy the skills into a project, or symlink them for all projects:

```bash
cp -R skills/sdlc* /path/to/project/.claude/skills/
# or
for d in "$PWD"/skills/sdlc*; do ln -s "$d" ~/.claude/skills/; done
```

List the project's test, build and lint commands in its `CLAUDE.md`. Then:

```
/sdlc I have an idea: customers should see their claim status in the portal.
/sdlc small fix: total() in calc.py skips the last number
/sdlc where are we?
```

These skills overlap with the superpowers and agent-skills plugins and claim
precedence inside an `sdlc/` change. If another plugin keeps taking over,
start with `/sdlc` or disable it via `/plugin`.

## This repo

- `skills/`: the nine skills with their templates and agent prompts.
- `tests/check-skills.sh`: checks each skill's structure; run it after edits.
- `docs/`: the flow diagram, and the design and plan this set was built from.

TDD, debugging and reviewer content adapted from
[superpowers](https://github.com/obra/superpowers) by Jesse Vincent (MIT).
