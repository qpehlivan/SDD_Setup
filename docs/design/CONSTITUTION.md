# Project Constitution

These are the non-negotiable principles for every feature that goes through this pipeline.
`sdd-hld`, `sdd-tech`, and `sdd-tdd` all check their output against this file before calling a
phase done. Amend this file deliberately (it's a decision worth a commit message of its own) —
don't let an individual feature branch quietly override it.

## 1. Test-First, Not Test-Eventually
No production code is written before a failing test exists for it. Red → Green → Refactor is
mandatory, not a suggestion. A PR that adds `src/main` code without a preceding test commit
fails review, tooling or not.

## 2. Every Requirement Is Traceable
Every requirement gets an ID (`HLD-<section>.<n>`). Every TECH RTM row maps that ID to a
component *and* a test ID. Every test declares the requirement ID it satisfies. An ID with no
test, or a test with no ID, is a bug in the spec — not a detail to clean up later.

## 3. Rigor Matches Tier, Not Habit
Classify the change's Tier (0/1/2, see `SDD_PIPELINE.md`) before opening any design doc. Writing
a full TECH doc for a Tier 0 typo fix is as wrong as skipping HLD for a Tier 2 new subsystem.
Ceremony that doesn't scale down gets abandoned — matching it to the tier is what keeps this
pipeline actually in use.

## 4. Ambiguity Is Marked, Never Silently Resolved
When a requirement is unclear, the doc gets an explicit `[NEEDS CLARIFICATION: <question>]`
marker and the question is put to you directly. A plausible-sounding default is worse than a
visible gap — it hides the decision instead of surfacing it.

## 5. Simplicity Over Speculation
Build for the requirement in front of you. No abstraction, config knob, or extension point for a
future requirement that isn't written down yet.

## 6. Design Docs Travel With Their Code
An HLD/TECH/ER doc and the code that implements it merge on the same branch, same PR. A design
doc merged without code (or vice versa) is a drift risk, not a milestone.
