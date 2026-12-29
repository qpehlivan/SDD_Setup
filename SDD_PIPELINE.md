# SDD Playbook: End-to-End Pipeline & Template Guide (v2)

This playbook establishes the blueprint for your **Software Design & Development (SDD) Pipeline**:
Business Concept (HLD) → Engineering Design (TECH/ER) → TDD Implementation. v2 adds three things
v1 didn't have: a **Tier** system so ceremony scales with change size, **requirement-ID
traceability** all the way from HLD to test, and **Claude Code skills** that drive each phase
instead of leaving you to fill in markdown alone.

---

## Pipeline Overview

```
       Phase 1: High-Level Design (HLD)              Skill: /sdd-hld
     ┌──────────────────────────────────┐
     │      Business & Product Specs     │ ◄── Focus: "What & Why" (Objectives, Scope, NFRs)
     └────────────────┬─────────────────┘
                      │
                      ▼
       Phase 2: Technical & ER Design (TECH)         Skill: /sdd-tech
     ┌──────────────────────────────────┐
     │     Engineering Specifications   │ ◄── Focus: "How" (Architecture, RTM, APIs, Schemas)
     └────────────────┬─────────────────┘
                      │
                      ▼
       Phase 3: TDD Implementation                    Skill: /sdd-tdd
     ┌──────────────────────────────────┐
     │      Red-Green-Refactor Cycle    │ ◄── Focus: "Execution" (one RTM row at a time)
     └──────────────────────────────────┘
```

Every phase reads `docs/design/CONSTITUTION.md` first — the non-negotiable rules (test-first,
traceability, ambiguity gets marked not guessed, docs travel with code) that all three skills
enforce.

---

## Tiers — matching rigor to change size

Classify a change *before* opening any design doc:

| Tier | What it looks like | HLD | TECH | ER |
| :--- | :--- | :--- | :--- | :--- |
| **0** | Bug fix, typo, config/dependency bump, no new behavior, no schema change | Skipped — one-line rationale in the PR description | Skipped | Skipped |
| **1** | New feature/behavior inside the existing architecture, no new external dependency or migration | Trimmed (Summary, Scope, NFRs mandatory) | §§6-8 and 10-11 may be skipped if not applicable | Only if schema touched |
| **2** | New subsystem, new external integration, schema-changing migration | Full | Full | Only if schema-heavy (new tables, major migrations) |

Getting the tier wrong in the direction of "too heavy" is what kills SDD processes in practice —
when in doubt, ask `/sdd-hld`, don't default to Tier 2.

---

## Repository Layout

```
SDD_Setup/
├── docs/design/
│   ├── CONSTITUTION.md          # non-negotiable principles, read by every skill
│   ├── TEMPLATE_HLD.md          # Phase 1 template (Tier + HLD-3.<n> req IDs)
│   ├── TEMPLATE_TECH.md         # Phase 2 template (RTM: req ID -> component -> Test ID)
│   ├── TEMPLATE_ER.md           # Phase 2b template, only for schema-heavy Tier 2 work
│   ├── HLD-order-discount.md    # worked example (Tier 1) — read this before writing your first real one
│   └── TECH-order-discount.md   # matching worked example
├── .claude/skills/
│   ├── sdd-hld/SKILL.md         # drives Phase 1
│   ├── sdd-tech/SKILL.md        # drives Phase 2
│   └── sdd-tdd/SKILL.md         # drives Phase 3
├── .github/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/sdd-gate.yml   # CI: doc-presence gate (Tier-aware) + traceability + build
├── scripts/
│   ├── check_traceability.sh    # HLD -> RTM -> test chain
│   └── check_design_docs.sh     # Tier-aware doc-presence gate, shared by every CI platform
├── stack-kits/
│   ├── README.md                # what a stack-kit is, how to add one
│   ├── java-maven/               # Java 19, Maven, JUnit5/Mockito/AssertJ
│   └── playwright-ts/            # Playwright + TypeScript, GitLab CI, Copilot instructions
└── bootstrap.sh                  # copy core + a stack-kit into a new project
```

Design docs live inside each project repo (**Approach A**), versioned alongside the code that
implements them — carried over from v1, still the right call for a solo, multi-project setup.

---

## Worked Example: Order Discount Calculator (Tier 1)

Rather than a copy-paste tutorial, this repo ships a real, passing example so you can see the
whole chain wired up:

- `docs/design/HLD-order-discount.md` — Tier 1 HLD. Requirement `HLD-3.1`: 10% discount above
  $100. `HLD-3.2`: no discount at or below $100.
- `docs/design/TECH-order-discount.md` — RTM maps each requirement to
  `DiscountCalculatorTest#appliesTenPercentDiscountAboveThreshold` /
  `#appliesNoDiscountAtOrBelowThreshold`.
- `stack-kits/java-maven/src/test/java/com/example/DiscountCalculatorTest.java` — tests tagged
  `@DisplayName("HLD-3.1: ...")` / `("HLD-3.2: ...")`.
- `stack-kits/java-maven/src/main/java/com/example/DiscountCalculator.java` — the implementation.

Run `./scripts/check_traceability.sh` from the repo root — it verifies every HLD requirement has
an RTM row, every RTM row's Test ID exists as a real test method, and every test's `@DisplayName`
prefix points at a real requirement. This is exactly what `sdd-gate.yml` runs on every PR.

---

## Git Branching & PR Workflow

```
main       ─────────────────────────────────────────────────────────► [MERGED]
             \                                                    / (PR, sdd-gate.yml passes)
              \                                                  /
feature/xxx    └─ /sdd-hld ─── /sdd-tech ─── /sdd-tdd (per RTM row) ┘   [IN PROGRESS]
```

1. `git checkout -b feature/my-new-feature`
2. Run `/sdd-hld` — it classifies the tier and, unless Tier 0, writes `docs/design/HLD-*.md`.
3. Run `/sdd-tech` — writes `docs/design/TECH-*.md` (and `ER-*.md` if schema-heavy), building the
   RTM before anything else.
4. Run `/sdd-tdd` — works the RTM one row at a time: RED (failing test named per the RTM's Test
   ID) → GREEN (minimum code) → REFACTOR. Runs `check_traceability.sh` and the stack-kit's
   build/test command when every row is done.
5. Open a PR using `.github/PULL_REQUEST_TEMPLATE.md`. `sdd-gate.yml` blocks the merge if:
   Tier ≥1 and no matching HLD+TECH docs are on the branch, or the traceability script fails, or
   the build/tests fail.

---

## Bootstrapping a New Project

```bash
./bootstrap.sh ../MyAwesomeProject java-maven      # or: playwright-ts
cd ../MyAwesomeProject
git init                                           # skip if you bootstrapped into a cloned repo
```

See `stack-kits/README.md` for what a kit contains and how to add one for another language.
