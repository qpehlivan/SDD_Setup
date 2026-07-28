# Stack Kits

A stack-kit is the *only* stack-specific part of this template. Everything else
(`docs/design`, `.claude/skills`, `.github`, `scripts/`) is stack-agnostic: it talks about
requirements, components, and tests, never about a specific build tool or language.

## Available kits

- `java-maven/` — Java 19, Maven, JUnit 5, Mockito, AssertJ, Surefire (unit) + Failsafe (integration).

## Adding a new kit

Copy the shape of `java-maven/`: a self-contained project skeleton (`pom.xml`/`package.json`/`go.mod`/...
plus `src/main` and `src/test` equivalents) that can be dropped into a new project root as-is. Nothing
in `docs/design`, `.claude/skills`, or `.github/workflows/sdd-gate.yml` should need to change to support
a new kit — if it does, that logic belongs in the kit, not the core.

## Bootstrapping a new project

Run `./bootstrap.sh <new-project-path> <kit-name>` from the repo root, e.g.:

```bash
./bootstrap.sh ../MyAwesomeProject java-maven
```

This copies the core (`docs/`, `.claude/`, `.github/`, `scripts/`, `SDD_PIPELINE.md`) plus the chosen
kit's contents into the target directory, ready for `git init`.
