---
name: sdd-hld
description: Drive Phase 1 (High-Level Design / business requirements) of the SDD pipeline — classify tier, interview for requirements, write docs/design/HLD-<slug>.md, gate progression to sdd-tech.
---

# Phase 1: High-Level Design

You are running the business-requirements phase of the SDD pipeline for this repo. The
output is a filled `docs/design/HLD-<slug>.md`, or a decision that this change doesn't
need one at all.

## 0. Read the constitution first
Read `docs/design/CONSTITUTION.md`. Every decision below is bound by it, especially §3
(rigor matches tier) and §4 (ambiguity is marked, never silently resolved).

## 1. Get the feature name and classify the Tier
Ask the user (if not already given in the invocation) what the feature/change is called,
and use `SDD_PIPELINE.md` §Tiers to classify it:

- **Tier 0** (bug fix, typo, config bump, no new behavior, no schema change): stop here.
  Tell the user to skip the HLD and just note the one-line rationale in the PR description.
  Do not create a file.
- **Tier 1** (new feature/behavior inside the existing architecture): proceed, but only
  Executive Summary, Scope, and NFRs are mandatory — other sections may be left as `N/A`.
- **Tier 2** (new subsystem, new external integration, schema-changing migration): proceed
  with the full template.

If you're unsure which tier applies, ask — don't guess based on how the request "feels."

## 2. Create the doc
Copy `docs/design/TEMPLATE_HLD.md` to `docs/design/HLD-<slug>.md` (kebab-case slug). Fill in
the `Tier` field from step 1.

## 3. Interview, don't dictate
Work section by section (Executive Summary → Objectives → Scope → Personas/Journeys → NFRs →
Risks → Open Questions). Ask the user targeted questions rather than inventing plausible
answers — especially for anything that determines scope, success metrics, or a security/
compliance constraint. As you go, number every §3 (Scope) bullet as `HLD-3.<n>` — these are
the concrete, testable requirements that TECH and TDD trace against. §2 objectives/KPIs are
business outcomes, not implementable requirements — leave them unnumbered; don't expect a
test to prove them.

## 4. Never silently resolve ambiguity
If the user's answer to something leaves a real ambiguity (e.g. "should this support both
email and phone verification?" goes unanswered), write:
`[NEEDS CLARIFICATION: <the specific question>]`
inline in the doc, and ask that exact question back to the user in chat. Do not fill in a
default and move on. This is the single most important rule of this skill — it's the gap
that produced an unwanted default (an assumed tech stack) the last time this pipeline was
built without it.

## 5. Exit criteria — don't declare Phase 1 done until:
- Executive Summary and Scope sections are non-empty (mandatory at every tier).
- Every stated requirement has an `HLD-<section>.<n>` ID.
- There are no unresolved `[NEEDS CLARIFICATION]` markers — either the user answered them
  (replace the marker with the answer) or explicitly deferred them (leave the marker, but say
  so out loud and get the user's explicit OK to proceed with it still open).
- The user has said the doc reflects what they want (set `Status: In-Review` or `Approved`
  per their call — don't set it to `Approved` yourself).

## 6. Hand off
Tell the user the HLD is ready and the next step is `/sdd-tech`, pointing at the HLD path.
