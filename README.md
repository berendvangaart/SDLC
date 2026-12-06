# sdlc-* skills

A small set of Claude Code skills that take a change from idea to verified,
documented feature through a chain of committed artifacts, with a human at
every gate. Plain skill folders: no plugin, no installer.

```
idea → intent.md → spec.md → plan.md → code + tests → review per wave → qa.md → feature docs
```

## Why

The skills follow Anthropic's *The AI-Native SDLC Playbook* (Louis Claxton,
Anthropic). The ideas they put into practice:

- **Code is no longer the bottleneck.** Planning, review and testing are. The
  skills speed those up without dropping control.
- **Every stage commits an artifact the next stage reads.** `intent.md` →
  `spec.md` → `plan.md` → diff + tests → review findings → `qa.md`. Nobody
  re-explains the idea; the chain of files is the audit trail of who asked
  for what, what was decided, what was built and who approved it.
- **Humans stay at the gates.** The agent writes and flags concerns; the
  human reviews what was flagged and decides, instead of starting each stage
  from scratch.
- **Nothing is implemented without an accepted plan.**
- **The agent that wrote the code never approves it.** Each wave is reviewed
  by a separate reviewer agent, and QA is done by a separate QA agent. Both
  get fresh context: the artifacts and the commit range, never the builder's
  reasoning.
- **Always give Claude a feedback loop.** Tests, builds, proof commands,
  screenshots. "Done" means pasted evidence, never "looks right".
- **Skills are institutional knowledge.** They are advisory: Claude follows
  them, but nothing enforces them. Hooks would be the deterministic layer on
  top; that is out of scope for now.

## Scope

| In scope now | Out of scope for now |
|---|---|
| Plan: intent, spec, plan in waves | Deploy and release: CI/CD, hooks as approval gates, managed settings |
| Design: requirements and design in the spec | Maintain: monitoring, closing the loop from production |
| Build: wave by wave, test first, debugging | Evals of these skills in CI |
| Test and QA: per-wave review, QA per acceptance criterion | Plugin or marketplace packaging, Jira and similar trackers |
| Docs: feature docs from verified behaviour | |

How the playbook's ideas map to skills:

| Playbook idea | Skill |
|---|---|
| Capture intent once, in the originator's words | `sdlc-intent` |
| Requirements and design in one pass, concerns flagged first | `sdlc-spec` |
| Plan before code; the plan is reviewable on its own | `sdlc-plan` |
| Build in verifiable increments with a feedback loop | `sdlc-build`, `sdlc-tdd` |
| The writer never approves; independent review | `sdlc-build` (reviewer agent) |
| Root cause before fix | `sdlc-debug` |
| Verify against acceptance criteria with evidence | `sdlc-qa` (QA agent) |
| Knowledge lives in files the team and agent read | `sdlc-docs` |
| Know where you are and what comes next | `sdlc` |

## The flow

Full path:

```
idea → sdlc-intent → [human approves intent.md]
     → sdlc-spec   → [human approves spec.md]
     → sdlc-plan   → [human approves plan.md]
     → sdlc-build  → wave 1 → reviewer agent → [human: next wave?] → wave 2 → …
     → sdlc-qa     → QA agent verifies every AC → [human accepts qa.md]
     → sdlc-docs   → [human approves docs]
```

Lite path, for small low-risk changes (one wave, no new interface such as an
API, schema, CLI flag, config format or public function):

```
idea → sdlc-intent (with acceptance criteria) → [human approves intent.md]
     → sdlc-build  → wave 1 → reviewer agent → [human: continue to QA?]
     → sdlc-qa     → QA agent verifies every AC → [human accepts qa.md]
```

Spec, plan and docs are skipped on lite, and the skip is recorded in
`intent.md` as `Path: lite`. Claude proposes the path; you decide.

A QA failure never gets patched inline: it becomes a fix wave through
`sdlc-build`, with its own review and human stop, and then QA re-runs every
acceptance criterion.

## The skills

| Skill | Reads | Writes | Purpose |
|---|---|---|---|
| `sdlc` | the change folder | nothing | Entry and router: finds the change for the current branch, says where it stands, invokes the next skill. |
| `sdlc-intent` | your idea, the project | `intent.md` | Asks one question at a time about problem, users, scope, success and constraints. Proposes type and path. Creates the branch. |
| `sdlc-spec` | `intent.md`, codebase, project rules | `spec.md` | Requirements and design together. Flagged concerns first. Numbered, testable acceptance criteria (`AC-1` …). Every open question answered or carried. |
| `sdlc-plan` | `intent.md`, `spec.md`, codebase | `plan.md` | Waves: each a working, verifiable deliverable with files, order of work, risks, the ACs it covers and exact proof commands. Risks and rejected alternatives written down. |
| `sdlc-build` | `plan.md` (lite: `intent.md`) | code, tests, `reviews/wave-N.md` | One wave at a time via `sdlc-tdd`, feedback loop until green, then a separate reviewer agent. Max two re-review rounds, then a human stop. |
| `sdlc-tdd` | | tests, code | Red, green, refactor. Bug fixes commit the failing test first. Never weakens a test to get green. Also works outside the flow. |
| `sdlc-debug` | | | Reproduce, isolate, hypothesise, verify; the fix goes back through `sdlc-tdd`. Three failed fixes means stop and question the design. Also works outside the flow. |
| `sdlc-qa` | ACs, how to run the project | `qa.md` | A separate QA agent checks every AC with real evidence (command output, screenshots for UI). PASS or FAIL per AC. |
| `sdlc-docs` | all artifacts, code, `qa.md` | feature doc | Documents verified behaviour only (default `docs/features/<slug>.md`), updates README or `CLAUDE.md` only where commands or conventions changed. |

## Gates that are never skipped

On both paths:

1. Human approval of `intent.md`.
2. A separate reviewer agent per wave, given the artifacts, the wave text and
   the commit range, not the builder's reasoning.
3. QA with pasted evidence for every acceptance criterion.
4. A human go/no-go after every wave.

When no subagent tool is available, the skills ask you to run the reviewer or
QA prompt in a fresh session (or check it yourself) instead of letting the
builder approve its own work.

## Artifacts in your project

```
sdlc/001-claim-status/
  intent.md
  spec.md
  plan.md
  reviews/wave-1.md, wave-2.md, …
  qa.md
```

`NNN` is the next free zero-padded number under `sdlc/`. A lite change has
only `intent.md`, `reviews/wave-1.md` and `qa.md` (each QA FAIL adds a fix
wave: `reviews/wave-2.md`, …).

## Branches and commits

- **Branch:** the project's convention from `CLAUDE.md` or `CONTRIBUTING.md`
  if it has one, else `feat/<slug>`, `fix/<slug>` or `chore/<slug>` by the
  intent's type. `sdlc-intent` creates it before writing anything.
- **Never commit to the default branch.**
- **Approval is permission to commit** on that branch: one commit per
  approved artifact, one per wave (a bug fix commits its failing test first),
  plus review fixes and the review file.
- **Never push, open a PR or merge automatically.** That stays with you.

## Changing approved artifacts

- `plan.md` may change during build, in the same commit as the code that
  deviates from it.
- `intent.md` and `spec.md` change only with your re-approval, logged as a line
  in their `## Changes` section (date, what, why, approved by).
- Builder, reviewer and QA may *propose* a change but never edit acceptance
  criteria themselves, so the bar cannot be quietly lowered to get green.

## Using the skills

There is no installer, by design. Copy or symlink the skill folders where
Claude Code looks for skills.

For one project (copy, so the project pins its own version):

```bash
mkdir -p /path/to/project/.claude/skills
cp -R skills/sdlc* /path/to/project/.claude/skills/
```

For all your projects (symlink, so edits in this repo are live at once):

```bash
mkdir -p ~/.claude/skills
for d in "$PWD"/skills/sdlc*; do ln -s "$d" ~/.claude/skills/; done
```

Start a new Claude Code session afterwards so the skills are picked up. Make
sure the project's `CLAUDE.md` lists its test, build and lint commands: the
plan, review and QA steps use them as the feedback loop.

### Quick start

Full path, for a feature or anything non-trivial:

```
/sdlc
I have an idea: customers should see their claim status in the portal.
```

Lite path, for a small fix. Mention the flow, otherwise Claude may treat it as
a plain bug fix (`sdlc-debug` / `sdlc-tdd`) without the artifacts:

```
/sdlc small fix: total() in calc.py skips the last number
```

Resume or ask where you are at any time:

```
/sdlc where are we?
```

Claude asks its questions one at a time, shows each artifact and waits for an
explicit approval before committing. After every wave it stops and asks
whether to continue.

## Coexisting with superpowers and agent-skills

These skills were written to sit next to the superpowers and agent-skills
plugins, which overlap:

| Stage | Overlapping skills |
|---|---|
| Intent | superpowers `brainstorming`; agent-skills `interview-me`, `idea-refine`, `spec-driven-development` |
| Spec | agent-skills `spec-driven-development`; superpowers `brainstorming` |
| Plan | superpowers `writing-plans`; agent-skills `planning-and-task-breakdown` |
| Build | superpowers `subagent-driven-development`, `executing-plans`; agent-skills `incremental-implementation` |
| TDD | superpowers `test-driven-development`; agent-skills `test-driven-development` |
| Debug | superpowers `systematic-debugging`; agent-skills `debugging-and-error-recovery` |
| QA | superpowers `verification-before-completion` |
| Docs | agent-skills `documentation-and-adrs` |

Every `sdlc-*` description except `sdlc-tdd` and `sdlc-debug` (which also
trigger outside the flow) says that it takes precedence over these while
you work on an `sdlc/` change; inside a wave, `sdlc-build` invokes `sdlc-tdd`
by name. That is a hint to Claude, not a guarantee. If
an overlapping plugin keeps winning, disable it for the project or for
yourself:

- run `/plugin` in Claude Code and disable it from the installed-plugins list,
- or `claude plugin disable <plugin> --scope project` (or `user`, `local`),
- or set it to `false` under `enabledPlugins` in `.claude/settings.json`
  (project) or `~/.claude/settings.json` (user):

```json
{ "enabledPlugins": { "superpowers@claude-plugins-official": false } }
```

Invoking `/sdlc` explicitly also helps.

## This repository

```
README.md
skills/
  sdlc/            SKILL.md
  sdlc-intent/     SKILL.md, intent-template.md
  sdlc-spec/       SKILL.md, spec-template.md
  sdlc-plan/       SKILL.md, plan-template.md
  sdlc-build/      SKILL.md, reviewer-prompt.md, review-template.md
  sdlc-tdd/        SKILL.md, writing-good-tests.md
  sdlc-debug/      SKILL.md, root-cause-tracing.md
  sdlc-qa/         SKILL.md, qa-agent-prompt.md, qa-template.md
  sdlc-docs/       SKILL.md, feature-doc-template.md
tests/check-skills.sh
docs/specs/        design of this skill set, with the reasoning
docs/plans/        the implementation plan it was built from
```

Check the skills after editing them:

```bash
bash tests/check-skills.sh
```

It checks the frontmatter (`name` matches the folder, `description` starts
with "Use when", no keys besides those two), the 200-line limit per
`SKILL.md`, that helper files a skill references exist in its folder, and
that no `SKILL.md` contains `../` or an absolute `/Users/` path. It does not test whether a skill
triggers; try that by hand with a few prompts in a scratch project.

## Attribution

- Philosophy: *The AI-Native SDLC Playbook* by Louis Claxton, Anthropic.
- `sdlc-tdd`, `sdlc-debug` and the reviewer prompt in `sdlc-build` are
  adapted from [superpowers](https://github.com/obra/superpowers) by Jesse
  Vincent, MIT licence.
