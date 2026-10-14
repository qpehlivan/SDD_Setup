#!/usr/bin/env bash
# Doc-presence gate (CONSTITUTION.md §3 and §6), shared by every CI system the stack-kits use.
#
# Fails when a change touches implementation or test code, the PR/MR description does not
# declare "Tier: 0", and the branch does not add or change both a docs/design/HLD-*.md and a
# docs/design/TECH-*.md.
#
# Input:
#   stdin           changed file paths, one per line (e.g. `git diff --name-only base...HEAD`)
#   CHANGE_BODY     the PR/MR description text
#
# Implementation paths are src/ and tests/ at the project root (a bootstrapped project) or
# under stack-kits/<kit>/ (this template repo itself).
set -euo pipefail

IMPL_PATHS='^(stack-kits/[^/]+/)?(src|tests)/'

changed_files=$(cat)
touches_impl=$(echo "$changed_files" | grep -E "$IMPL_PATHS" || true)

if [ -z "$touches_impl" ]; then
  echo "No src/ or tests/ changes; skipping doc-presence check."
  exit 0
fi

if echo "${CHANGE_BODY:-}" | grep -qiE '^Tier:\s*0'; then
  echo "Change declares Tier 0; skipping doc-presence check."
  exit 0
fi

has_hld=$(echo "$changed_files" | grep -E '^docs/design/HLD-.*\.md$' || true)
has_tech=$(echo "$changed_files" | grep -E '^docs/design/TECH-.*\.md$' || true)

if [ -z "$has_hld" ] || [ -z "$has_tech" ]; then
  echo "::error::This change touches src/ or tests/, doesn't declare 'Tier: 0' in its description, and has no matching docs/design/HLD-*.md + TECH-*.md on the branch. Run /sdd-hld and /sdd-tech, or declare 'Tier: 0' if this really doesn't need them."
  exit 1
fi

echo "Doc presence check passed."
