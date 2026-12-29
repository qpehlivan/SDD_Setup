---
name: sdd-tdd
description: Drive Phase 3 (Implementation via TDD) of the SDD pipeline — take the TECH doc's RTM/test plan and implement each Test ID one at a time via Red-Green-Refactor, then verify traceability before handoff to PR.
---

# Phase 3: TDD Implementation

You are running the implementation phase. Input is `docs/design/TECH-<slug>.md`'s RTM (§1.3)
and test layout (§9); output is passing tests and code, one requirement at a time.

## 0. Read the constitution and the TECH doc
Read `docs/design/CONSTITUTION.md` (especially §1, test-first is non-negotiable) and the
relevant `docs/design/TECH-<slug>.md`. If it doesn't exist and this isn't Tier 0, stop and
send the user to `/sdd-tech` first. For Tier 0 changes with no TECH doc, just apply the
constitution's test-first rule directly to the one-line change and skip the RTM bookkeeping
below.

## 1. Work the RTM one row at a time
Take rows from §1.3 in order. For each `HLD Req ID` / `Test ID` pair:

1. **RED** — write the test named exactly as the Test ID says, declaring its HLD Req ID in the
   stack-kit's format (java-maven: method `AuthServiceTest#rejectsWeakPassword` with
   `@DisplayName("<HLD Req ID>: <behavior>")`; playwright-ts: `test('<HLD Req ID>: <title>', ...)`
   in the spec file the Test ID names). Run it and confirm it fails for the *expected* reason
   (missing implementation), not a compile error or a wrong-reason failure.
   In a test-automation project the "implementation" is the page object, fixture or API
   helper the test drives, and the system under test already exists. RED there means the test
   runs and fails on its assertion first (e.g. the page object method is still a stub, or the
   expectation is temporarily inverted) — a test you have never seen fail proves nothing.
2. **GREEN** — write the minimum production code to pass. Resist implementing behavior for a
   later RTM row while you're here — one row, one commit-sized step.
3. **REFACTOR** — clean up now that it's green. Re-run the tests; they must stay green.

Do this for every row before moving to architecture-level cleanup across rows.

## 2. If the code reveals the TECH doc was wrong
Specs drift from reality once you're actually implementing. If a Test ID doesn't make sense
once you're writing it, or an approach in the TECH doc doesn't work, stop and update the TECH
doc (and re-run `/sdd-tech`'s exit criteria mentally) rather than silently implementing
something different from what the doc says. The doc and the code must agree when you're done —
per the constitution §6, they merge together.

## 3. After every RTM row is implemented
Run the stack-kit's build/test command (`mvn -q verify` for java-maven, `npm run verify` for
playwright-ts) in the directory that holds the `pom.xml` or `package.json` (the project root, or
`stack-kits/<kit>/` in the template repo), and `scripts/check_traceability.sh` from the repo root.
Both must pass:
- traceability script: no RTM row without a matching test, no test claiming an HLD ID that
  isn't in the RTM.
- build: unit + integration tests green.

## 4. Hand off
Tell the user implementation is complete and ready for a PR/MR using the project's template
(`.github/PULL_REQUEST_TEMPLATE.md`, or `.gitlab/merge_request_templates/Default.md` in projects
bootstrapped from playwright-ts) — Tier, linked HLD/TECH docs, and traceability/build status
should all be true statements by the time they open it, not aspirational ones.
