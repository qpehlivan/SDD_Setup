# Stack Kits

A stack-kit is the *only* stack-specific part of this template. Everything else
(`docs/design`, `.claude/skills`, `.github`, `scripts/`) is stack-agnostic: it talks about
requirements, components, and tests, never about a specific build tool or language.

## Available kits

- `java-maven/` — Java 19, Maven, JUnit 5, Mockito, AssertJ, Surefire (unit) + Failsafe (integration).
  Test ID: `ClassName#methodName`; the test carries `@DisplayName("HLD-x.y: ...")`.
- `playwright-ts/` — Playwright Test + TypeScript (UI and API tests), ESLint, Prettier, and a
  GitLab CI pipeline (`.gitlab-ci.yml`: SDD gate → type check/lint → smoke → full suite →
  GitLab Pages report) plus a GitLab merge-request template. Ships GitHub Copilot repo
  instructions; Copilot agent mode reads the core's `.claude/skills/`, so `/sdd-hld`,
  `/sdd-tech` and `/sdd-tdd` work there too. Test ID: `file.spec.ts#title`; the test is written as
  `test('HLD-x.y: title', ...)`, and the traceability script checks that `HLD-x.y` matches
  the RTM row. Build/test: `npm run verify`.

## Adding a new kit

Copy the shape of `java-maven/`: a self-contained project skeleton (`pom.xml`/`package.json`/`go.mod`/...
plus `src/main` and `src/test` equivalents) that can be dropped into a new project root as-is. Nothing
in `docs/design` or `.claude/skills` should need to change to support a new kit — if it does, that
logic belongs in the kit, not the core. Two shared pieces are allowed to know about kits:
`scripts/check_traceability.sh` (one Test ID format per kit) and the CI gate. A kit that targets
another CI platform ships its own pipeline file that calls `scripts/check_design_docs.sh` and
`scripts/check_traceability.sh`, and `bootstrap.sh` then leaves out the core's GitHub-only `.github/`.

## Bootstrapping a new project

Run `./bootstrap.sh <new-project-path> <kit-name>` from the repo root, e.g.:

```bash
./bootstrap.sh ../MyAwesomeProject java-maven
```

This copies the core (`docs/`, `.claude/`, `.github/`, `scripts/`, `SDD_PIPELINE.md`) plus the chosen
kit's contents into the target directory. The target can be an empty folder or a freshly cloned
empty repo. The order-discount worked example is left out, so a new project's traceability check
starts clean.
