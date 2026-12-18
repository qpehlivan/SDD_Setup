# 🏗️ SDD_Setup: Software Design & Development Bootstrap Template (v2)

[![Java Version](https://img.shields.io/badge/Java-19+-orange.svg)](https://jdk.java.net/)
[![Maven](https://img.shields.io/badge/Maven-3.x-blue.svg)](https://maven.apache.org/)
[![TDD Stack](https://img.shields.io/badge/Testing-JUnit5%20%7C%20Mockito%20%7C%20AssertJ-green.svg)](https://junit.org/junit5/)
[![License](https://img.shields.io/badge/License-MIT-purple.svg)](LICENSE)

An AI-driven pipeline for taking an engineering org from **Business Requirements** to a tested
**Implementation** via Test-Driven Development — with rigor that scales to the size of the
change, and traceability from requirement to test enforced by CI, not by discipline alone.

This repository is a **Git Template Repository**. Instantiate it (or run `bootstrap.sh`) to
start a new project with the pipeline, its automation, and a stack-kit pre-wired.

> **About this repo:** built and run solo, as a portfolio piece — but designed for team/company
> adoption, not just organizing one person's work. That's why the templates keep things like
> Product Owner sign-off, Compliance review, and multi-persona sections instead of trimming down
> to a single-user tone: the point is to demonstrate bringing AI-enforced spec-driven development
> into a real engineering org, not just to journal my own solo changes.

> **Prior art:** the phase structure and `CONSTITUTION.md` concept were deliberately modeled on
> current spec-driven-development tooling — [GitHub Spec Kit](https://github.com/github/spec-kit)'s
> `/constitution → /specify → /plan → /tasks → /implement` flow and AWS Kiro's
> `requirements.md → design.md → tasks.md` — rather than invented from scratch. What's specific to
> this repo is the Tier system, the HLD→TECH→test traceability script, and the stack-kit split.
> See `PIPELINE_REBUILD_PLAN.md` §8 for the full rationale.

> **Applied example:** [playwright-toolshop-tests](https://gitlab.com/qpehlivan/playwright-toolshop-tests)
> is a Playwright + TypeScript UI and API suite bootstrapped from the `playwright-ts` stack-kit
> (GitLab CI, HTML report published to GitLab Pages).

---

## 🏛️ The SDD Pipeline

```
┌─────────────────────────────────┐
│  1. High-Level Design  (/sdd-hld)│ ◄── docs/design/TEMPLATE_HLD.md — What & Why, Tier, HLD-3.<n> reqs
└────────────────┬────────────────┘
                 ▼
┌─────────────────────────────────┐
│  2. Technical Design (/sdd-tech)│ ◄── TEMPLATE_TECH.md + TEMPLATE_ER.md — How, RTM: req→component→Test ID
└────────────────┬────────────────┘
                 ▼
┌─────────────────────────────────┐
│  3. Implementation   (/sdd-tdd) │ ◄── One RTM row at a time: Red → Green → Refactor
└─────────────────────────────────┘
```

Full detail (including a real, passing worked example) is in **[SDD_PIPELINE.md](SDD_PIPELINE.md)**.

---

## 🚀 What's in v2

* **Tiers (0/1/2):** a typo fix doesn't get an 11-section design doc; a new subsystem does.
  Thresholds are defined in `SDD_PIPELINE.md`.
* **A constitution:** `docs/design/CONSTITUTION.md` holds the non-negotiables (test-first,
  traceability, mark ambiguity instead of guessing) that all three skills below enforce.
* **Claude Code skills, not just templates:** `/sdd-hld`, `/sdd-tech`, `/sdd-tdd` interview you
  phase by phase and refuse to call a phase done until it's actually complete.
* **Requirement-ID traceability:** every HLD requirement (`HLD-3.<n>`) has an RTM row with a
  named test; `scripts/check_traceability.sh` fails if any link in that chain is missing.
* **A CI gate, not an honor system:** `.github/workflows/sdd-gate.yml` blocks a PR that touches
  implementation code without matching design docs (unless it's declared Tier 0), or fails
  traceability, or fails the build.
* **Stack-kits:** the pipeline itself (docs, skills, CI, traceability) is language-agnostic.
  Two kits today: `stack-kits/java-maven/` (JUnit 5, Mockito, AssertJ, Surefire + Failsafe) and
  `stack-kits/playwright-ts/` (Playwright + TypeScript test suites, GitLab CI, Copilot repo
  instructions; Copilot agent mode picks up the same three skills). See [stack-kits/README.md](stack-kits/README.md).

---

## 🛠️ Quick Start

### Option 1 — GitHub template
1. **"Use this template"** on this repo → create your new repo.
2. Clone it, then pick a stack-kit and merge its contents into your project root (or start from
   `bootstrap.sh`'s output if you generated the new repo locally first).

### Option 2 — Local bootstrap
```bash
./bootstrap.sh ../MyAwesomeProject java-maven      # or: playwright-ts
cd ../MyAwesomeProject
git init                                           # skip if you bootstrapped into a cloned repo
```
Then update the `groupId`/`artifactId`/`name` in `pom.xml` (or `name` in `package.json`).

### Run your first feature through the pipeline
```bash
git checkout -b feature/my-new-feature
```
Then, in Claude Code: `/sdd-hld` → `/sdd-tech` → `/sdd-tdd`. Look at
`docs/design/HLD-order-discount.md` / `TECH-order-discount.md` first if you want to see a
completed Tier 1 example before doing your own.

Before opening a PR: `./scripts/check_traceability.sh` and your stack-kit's build/test command
(e.g. `mvn -q verify`, or `npm run verify` for playwright-ts) should both pass — the CI gate
(`sdd-gate.yml`, or the kit's `.gitlab-ci.yml`) re-checks both anyway.

---

## 📖 Deep-Dive Documentation

* **[SDD_PIPELINE.md](SDD_PIPELINE.md):** the full playbook — tiers, traceability, branching, and
  the worked example.
* **[docs/design/CONSTITUTION.md](docs/design/CONSTITUTION.md):** the non-negotiables.
* **[docs/design/TEMPLATE_HLD.md](docs/design/TEMPLATE_HLD.md) / [TEMPLATE_TECH.md](docs/design/TEMPLATE_TECH.md) / [TEMPLATE_ER.md](docs/design/TEMPLATE_ER.md):** the three phase templates.
* **[stack-kits/README.md](stack-kits/README.md):** what a stack-kit is and how to add one.

---

## 📄 License
This project is open-source and licensed under the [MIT License](LICENSE).
