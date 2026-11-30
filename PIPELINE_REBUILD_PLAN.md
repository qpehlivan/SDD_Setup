# SDD Pipeline — Rebuild Plan (v2)

Status: Implemented (v2); kept as the design rationale
Author: Atilla
Date: 2026-07-28
Supersedes: v1 output in `SDD_PIPELINE.md`, `docs/design/TEMPLATE_*.md`, `pom.xml`

---

## 0. Feedback on the Original Prompt

Original prompt:
> "Make me a plan to start from scratch and build a SDD pipeline for myself. The process should look like High level design (business requirements) -> technical design (Engineering requirements) -> Implementation (following TDD). You can store the plan in newly created .md file"

What it got right: it's a clear 3-phase mental model, and the model had enough to produce genuinely solid template *content* (RTM table, ERD, sequence diagrams, red-green-refactor walkthrough).

Gaps that shaped a weaker-than-it-could-be v1:

1. **No stack constraint given → the model guessed.** Result is a Java/Maven/Spring-flavored pipeline baked into what claims to be a generic template. If you touch other stacks, the "generic" template isn't actually reusable.
2. **"Pipeline" was interpreted as static docs, not a process with enforcement.** Nothing stops you from skipping HLD/TECH and coding directly — there's a `Status: Draft/Approved` field but no gate that checks it.
3. **No traceability past the TECH doc.** The RTM (HLD req → TECH component) is good, but it dead-ends there — nothing links a requirement ID to the actual test that proves it, so you can't answer "which test covers HLD-1.2?" without reading everything.
4. **No sizing/right-sizing.** Every feature — a typo fix or a new subsystem — gets the same 11-section TECH doc treatment. In practice this is why SDD processes get abandoned: the ceremony cost doesn't scale down.
5. **No tie-in to the fact you're doing this inside Claude Code.** You got documents to fill in by hand, not a workflow an assistant walks you through (prompts, validation, "you're missing section 3.2 before I let you move to Phase 2").
6. **No CI enforcement asked for.** `pom.xml` wires up Surefire/Failsafe locally, but nothing runs automatically on a PR — the "gate" between phases is purely a suggestion in prose.
7. **Templates assume a team** (Product Owner sign-off, Compliance review, Support Admin persona) when the stated goal was "for myself." Harmless, but it's boilerplate you'll delete every time.
8. **No mention of how the template evolves.** Once you've spun off `Project_Alpha` from this template, there's no story for pulling later improvements to the templates back into already-created projects.

None of this makes v1 wrong — it's a reasonable first draft. The rebuild below is aimed at closing exactly these gaps rather than starting over stylistically.

---

## 1. Goals for v2

- Solo-dev, reusable across projects and (optionally) across stacks.
- Rigor that scales *down* for small changes so the process survives contact with real work.
- A requirement ID is traceable end-to-end: HLD → TECH → test → code.
- The pipeline is something Claude Code actively drives (a skill per phase), not just markdown you fill in alone.
- Phase transitions are enforced by something mechanical (a CI check), not just a status field.

---

## 2. Key Decisions (defaults — flag if you'd choose differently)

| # | Decision | Rationale |
|---|---|---|
| D1 | Keep **Approach A**: design docs live inside each project repo, versioned with the code. | Already validated in v1; avoids doc/code drift. |
| D2 | Split the repo into a **stack-agnostic core** (`docs/design` templates, gating, skills, CI) and a **stack-kit** (`stack-kits/java-maven/` with the existing `pom.xml`). | Lets the same pipeline serve non-Java projects later without a rewrite. Default to shipping only the `java-maven` kit for now since that's what exists. |
| D3 | Add a **Tier system** — Tier 0 (trivial: skip HLD, one-line TECH note), Tier 1 (standard: trimmed HLD + full TECH), Tier 2 (major: full HLD + TECH + ER). | Matches ceremony to change size; the #1 reason lightweight SDD survives vs. gets abandoned. |
| D4 | **Requirement IDs are the spine**: `HLD-x.y` → TECH RTM row → test `@Tag("HLD-x.y")`/`@DisplayName` convention → referenced in PR description. | Closes the traceability gap identified above. |
| D5 | Build **Claude Code skills** for each phase (`/sdd-hld`, `/sdd-tech`, `/sdd-tdd`) that interview you, fill the template, and refuse to say "ready for next phase" until required sections are non-empty. | Turns static docs into an actual driven pipeline. |
| D6 | Add a **GitHub Actions gate**: any PR touching `src/main/**` at Tier ≥1 must include a matching `docs/design/HLD-*.md` and `TECH-*.md` on the branch, plus `mvn -q verify` must pass. | Mechanical enforcement instead of an honor system. |

---

## 3. Target Repository Layout

```
SDD_Setup/
├── README.md
├── SDD_PIPELINE.md                  # playbook (trimmed, tier-aware)
├── docs/
│   └── design/
│       ├── TEMPLATE_HLD.md          # v2: adds Tier + Req-ID column
│       ├── TEMPLATE_TECH.md         # v2: RTM gains "Test ID" column
│       └── TEMPLATE_ER.md           # unchanged content, minor trims
├── .claude/
│   └── skills/
│       ├── sdd-hld/SKILL.md
│       ├── sdd-tech/SKILL.md
│       └── sdd-tdd/SKILL.md
├── .github/
│   ├── PULL_REQUEST_TEMPLATE.md     # requires Tier + doc links + req IDs closed
│   └── workflows/sdd-gate.yml       # doc-presence + build/test gate
├── scripts/
│   └── check_traceability.sh        # greps req IDs across HLD/TECH/tests, reports orphans
└── stack-kits/
    └── java-maven/
        ├── pom.xml                  # today's pom.xml, moved here
        └── src/…                    # starter src/test layout
```

Bootstrapping a new project = copy core + one stack-kit into the new repo root (a `bootstrap.sh <stack-kit>` script, or just documented manual steps if you don't want to build the script).

---

## 4. Phase Definitions (deltas from v1, not a rewrite)

**Phase 1 — HLD** (`TEMPLATE_HLD.md`)
- Add a `Tier: [0/1/2]` field up top.
- Number every requirement/objective as `HLD-<section>.<n>` so Phase 2 can reference it.
- Tier 0: only sections 1 (summary) and 3 (scope) are mandatory; rest optional.

**Phase 2 — TECH** (`TEMPLATE_TECH.md`)
- Keep the RTM table, add a **Test ID** column so each row reads `HLD Req → Component → Test ID(s)`.
- Test IDs are just the eventual JUnit method names or `@Tag` values — written here *before* code, enforcing test-first thinking at the design level too.

**Phase 3 — TDD** (`src/test`, `src/main`)
- Convention: every test class tags or `@DisplayName`-prefixes with the HLD req ID it satisfies, e.g. `@DisplayName("HLD-1.2: sends verification email on registration")`.
- `scripts/check_traceability.sh` fails if a TECH RTM row has a Test ID that doesn't exist in `src/test`, or if a test claims a req ID not present in any HLD.

---

## 5. Automation to Build

1. **Claude Code skills** — one per phase, each: reads the relevant template, asks targeted questions, writes the filled doc, and checks required sections before saying the phase is done.
2. **PR template** — checkbox list: Tier selected, HLD linked (if Tier ≥1), TECH linked (if Tier ≥1), all RTM Test IDs present, `mvn verify` green.
3. **GitHub Actions workflow** — on PR: run `check_traceability.sh`, run `mvn -q verify` from the active stack-kit, fail fast with a clear message pointing at what's missing.
4. **Traceability script** — plain bash/grep, no new dependency; keep it simple enough to read in one sitting.

---

## 6. Build Order (milestones)

- **M0** — Confirm decisions in §2, especially D2 (multi-stack vs Java-only) and D3's tier thresholds.
- **M1** — Restructure repo: move current `pom.xml`/`src` into `stack-kits/java-maven/`.
- **M2** — Rewrite the three templates with Tier + Req-ID/Test-ID columns.
- **M3** — Write the three Claude Code skills.
- **M4** — Add PR template + `sdd-gate.yml` GitHub Action.
- **M5** — Write `check_traceability.sh`.
- **M6** — Dry-run end-to-end: one Tier 0 change and one Tier 1 feature, to sanity-check the ceremony doesn't fight you.
- **M7** — Cut a v2 tag; update README's "Use this template" instructions to mention tiers and the bootstrap step.

---

## 7. Kept as-is from v1

Mermaid diagram conventions, the ER template's index/cache/migration sections, the discount-calculator TDD walkthrough in `SDD_PIPELINE.md`, and the Surefire/Failsafe unit-vs-integration split.

---

## 8. Decisions (resolved at execution time)

Per instruction, these were decided against current industry practice for AI-driven spec-driven development (GitHub Spec Kit's `/constitution → /specify → /clarify → /plan → /tasks → /implement` flow; AWS Kiro's `requirements.md → design.md → tasks.md`), rather than left open:

- **D2 — Stack scope: split now.** Both reference implementations decouple the spec artifacts from the implementation stack entirely. `stack-kits/java-maven/` houses today's `pom.xml`/`src`; the core (`docs/design`, skills, CI gate) stays stack-agnostic. Only the `java-maven` kit ships for now — more kits are added the same way, not by generalizing the core further.
- **Tier thresholds — defined concretely:**
  - **Tier 0**: bug fix, typo, config/dependency bump, no new public behavior, no schema change. Skip HLD; one-line rationale in the PR description suffices for TECH.
  - **Tier 1**: new feature/endpoint/behavior inside the existing architecture, no new external dependency or schema migration. Trimmed HLD (Executive Summary, Scope, NFRs mandatory; rest optional) + full TECH.
  - **Tier 2**: new subsystem, new external integration, or a schema-changing migration. Full HLD + TECH + ER.
- **Skill granularity — three skills, not one parameterized skill.** Mirrors Spec Kit's separate slash commands (`/specify`, `/plan`, `/tasks`) rather than a single multiplexed command — each phase has a distinct interview and a distinct completeness check, so collapsing them into one skill with a mode argument would just move the branching into the prompt.
- **Added beyond the original plan — a `CONSTITUTION.md`.** Spec Kit's `/constitution` step establishes non-negotiable project principles *before* any spec, and every later phase is checked against it. v1 had no equivalent, so nothing stopped the model from silently picking defaults (this is exactly what happened with the stack choice in the original prompt). `docs/design/CONSTITUTION.md` now holds those principles, and all three skills read it before drafting.
- **Added beyond the original plan — `[NEEDS CLARIFICATION: ...]` markers.** Instead of an AI-driven phase silently guessing at an ambiguous requirement (as v1's prompt-driven generation did with the stack), the `sdd-hld` and `sdd-tech` skills insert an explicit marker and ask you directly rather than filling in a plausible-sounding default.
