# Plan: <title>

Spec: <relative link to spec.md>
Status: draft

<!--
Orientation example (claims status self-service). Delete this comment when filling in.
Each wave leaves the system working and verifiable on its own.
Depends on: none, or earlier waves only ("Wave 1, Wave 2"). Waves are independent (can be built
in parallel) when neither depends on the other and their Files lists share no path.

Example wave "Status endpoint" (heading level three, "Wave 1: ..."), with these fields:
Delivers: GET /claims/{id}/status for the claim owner.
Covers: AC-1
Depends on: none
Files: src/api/claims.ts (add route), src/api/claims.test.ts (new)
Order of work: 1. failing test for 200 and 403; 2. route and query; 3. refactor.
Risks: status values differ between claims-core and the portal.
Proof: `npm test -- claims` -> 2 passed, 0 failed
-->

## Waves

### Wave 1: <deliverable, a working verifiable slice>

Delivers: <what works after this wave, in one sentence>
Covers: AC-1
Depends on: none
Files:
- `<path>`: <create|modify>, <what changes>

Order of work:
1. <step, tests first>

Risks: <what could go wrong in this wave>
Proof:
- `<exact command>` -> <expected output>

## Risks and what could break

<Existing behaviour, callers, data, performance. Name the riskiest wave and why.>

## Alternatives rejected

- <option>: <why rejected>
