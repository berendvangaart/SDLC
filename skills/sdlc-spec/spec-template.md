# Spec: <title>

Intent: <relative link to intent.md>
Status: draft

<!--
Orientation example (claims status self-service). Delete this comment when filling in.

Flagged concern: portal sessions must hold no new PII (intent) but the status
text may name the loss type. Contradicts: project CLAUDE.md "no claim details in
client storage". Proposed resolution: render server-side, no client caching.
Requirement: the portal shows status, next step and expected date for the
customer's own claims. E.g. acceptance criterion AC-1: GET /claims/{id}/status returns 200 with the three
fields for the owner and 403 for any other user.
Open question: third-party adjusters? carried: out of scope, tracked as follow-up.
-->

## Flagged concerns

<First, so the human reads these first. One bullet each: the concern, the policy or source it contradicts, a proposed resolution. Write "None found" only after checking project skills, CLAUDE.md and conventions.>

- <concern>: <policy or source>. Proposed: <resolution>.

## Requirements

<What the system must do and the constraints it works within. Policy from project skills, CLAUDE.md and conventions is applied here, not discovered later.>

- R-1: <requirement>

## Acceptance criteria

<Numbered, each observable and testable. Keep any from intent.md with the same number.>

- AC-1: <observable, testable statement>

## Design

<How it will work: components, interfaces, data, key decisions and why. Name existing files and patterns it follows.>

## Open questions

<Every open question from intent.md appears here, answered or carried.>

- <question> answered: <answer and basis>
- <question> carried: <why it stays open, who decides, when>

## Changes

<After approval, changes need human re-approval. One line each: date, what, why, approved by.>
