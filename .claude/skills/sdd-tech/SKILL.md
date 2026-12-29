---
name: sdd-tech
description: Drive Phase 2 (Technical Design / engineering requirements) of the SDD pipeline — read the HLD, produce docs/design/TECH-<slug>.md (and ER doc if needed) with a full requirements traceability matrix, gate progression to sdd-tdd.
---

# Phase 2: Technical Design

You are running the engineering-design phase. Input is an approved (or at least stable)
`docs/design/HLD-<slug>.md`; output is `docs/design/TECH-<slug>.md`, and
`docs/design/ER-<slug>.md` if the change is schema-heavy.

## 0. Read the constitution and the HLD
Read `docs/design/CONSTITUTION.md` and the relevant `docs/design/HLD-<slug>.md`. If no HLD
exists and this isn't Tier 0, stop and send the user to `/sdd-hld` first.

## 1. Confirm tier and scope carry-over
Copy the `Tier` from the HLD. At Tier 1, sections 6-8 and 10-11 of `TEMPLATE_TECH.md` may be
skipped if genuinely not applicable — say which ones you're skipping and why, don't skip
silently.

## 2. Create the doc
Copy `docs/design/TEMPLATE_TECH.md` to `docs/design/TECH-<slug>.md`. If the schema changes are
extensive (Tier 2, new tables/major migrations), also copy `TEMPLATE_ER.md` to
`docs/design/ER-<slug>.md` and link it from the TECH doc's §3.

## 3. Build the Requirements Traceability Matrix (§1.3) first
Before architecture or API details, walk every `HLD-<section>.<n>` requirement in the HLD and
add one RTM row per requirement: component/module, technical approach, and — critically — a
**Test ID** that will prove it, in the stack-kit's format (`ClassName#methodName` for java-maven,
`file.spec.ts#title` for playwright-ts). The Test ID doesn't need to exist yet;
it's the name the test will have once `/sdd-tdd` writes it. This is the row `/sdd-tdd` and
`scripts/check_traceability.sh` both key off, so every HLD requirement must appear here — no
skipped rows.

## 4. Fill the rest of the template
Architecture, tech stack (read the project's `pom.xml` or `package.json` for what's already in
use; in the template repo these are under `stack-kits/<kit>/` — don't introduce a new
language/framework without flagging it to the user first), data model, API specs,
sequence flows, security, scalability, observability, and §9's per-requirement test layout
(mirroring the RTM's Test IDs with input/expected-output detail).

## 5. Mark ambiguity, don't resolve it silently
Same rule as `/sdd-hld` §4: an unresolved engineering decision (e.g. "sync or async?") gets
`[NEEDS CLARIFICATION: <question>]` and a direct question to the user — never a silently
assumed default.

## 6. Exit criteria — don't declare Phase 2 done until:
- Every HLD requirement ID has exactly one (or more) RTM row.
- Every RTM row has a non-empty Test ID.
- §9's unit test layout matches the RTM's Test IDs one-for-one.
- No unresolved `[NEEDS CLARIFICATION]` markers, unless explicitly deferred with the user's OK.

## 7. Hand off
Tell the user the TECH doc is ready and the next step is `/sdd-tdd`, pointing at the TECH path.
