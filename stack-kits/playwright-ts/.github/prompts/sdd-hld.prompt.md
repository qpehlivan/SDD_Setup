---
agent: agent
description: 'Phase 1 of the SDD pipeline: classify the tier and write docs/design/HLD-<slug>.md'
---

Follow [the sdd-hld skill](../../.claude/skills/sdd-hld/SKILL.md) step by step. It was written
for Claude Code, but every step applies here too. Read
[the constitution](../../docs/design/CONSTITUTION.md) first.

In this repo, a Test ID has the form `file.spec.ts#title`, and the test is written as
`test('HLD-x.y: title', ...)` in that spec file (see [copilot-instructions](../copilot-instructions.md)).
The build/test command is `npm run verify`.
