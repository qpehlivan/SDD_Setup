---
agent: agent
description: 'Phase 3 of the SDD pipeline: implement the RTM in the TECH doc one row at a time, test first'
---

Follow [the sdd-tdd skill](../../.claude/skills/sdd-tdd/SKILL.md) step by step. It was written
for Claude Code, but every step applies here too. Read
[the constitution](../../docs/design/CONSTITUTION.md) first.

In this repo, a Test ID has the form `file.spec.ts#title`, and the test is written as
`test('HLD-x.y: title', ...)` in that spec file (see [copilot-instructions](../copilot-instructions.md)).
The build/test command is `npm run verify`.
