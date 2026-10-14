# Copilot instructions

This repo is a Playwright + TypeScript test suite built through a spec-driven pipeline
(HLD → TECH → TDD). Read `docs/design/CONSTITUTION.md` before proposing changes.

## Pipeline rules
- Every test implements one RTM row from a `docs/design/TECH-*.md` doc. Title it
  `HLD-<x.y>: <title>`, where `<x.y>` is that row's requirement ID and `<title>` matches the
  Test ID `file.spec.ts#<title>` in the RTM exactly. `scripts/check_traceability.sh` enforces this.
- Don't write a test for a requirement that has no RTM row; ask for the TECH doc to be updated first.
- If something is unclear, add `[NEEDS CLARIFICATION: <question>]` to the doc and ask; don't guess.

## Playwright style
- Locators: prefer `getByRole`, `getByLabel`, `getByText`, `getByTestId`; avoid CSS/XPath unless nothing else works.
- Assertions: web-first only (`await expect(locator).toBeVisible()`), never `isVisible()` + manual checks.
- Never use `page.waitForTimeout()` or other hard waits; rely on auto-waiting.
- Page objects live in `src/pages/`: constructor takes `Page`, locators are `readonly` fields,
  actions are `async` methods. No assertions inside page objects.
- API helpers live in `src/api/` and wrap Playwright's `APIRequestContext`.
- Shared setup goes in custom fixtures (`test.extend`), not in copy-pasted `beforeEach` blocks.
- Tags go in the test details: `test('HLD-3.1: ...', { tag: '@smoke' }, async ({ page }) => { ... })`.
- Every Playwright call is awaited.

## Before you finish
Run `npm run verify` and `./scripts/check_traceability.sh`; both must pass.
