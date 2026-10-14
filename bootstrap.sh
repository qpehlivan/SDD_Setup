#!/usr/bin/env bash
# Bootstraps a new project from this SDD template: copies the stack-agnostic
# core plus one stack-kit into a target directory.
#
# The target may be an empty folder or a freshly cloned, empty repo; an existing .git is left alone.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <target-project-path> <stack-kit-name>" >&2
  echo "Available kits:" >&2
  find "$(dirname "$0")/stack-kits" -maxdepth 1 -mindepth 1 -type d -exec basename {} \; >&2
  exit 1
fi

TARGET="$1"
KIT="$2"
ROOT="$(cd "$(dirname "$0")" && pwd)"
KIT_DIR="$ROOT/stack-kits/$KIT"

# The order-discount worked example lives in this template repo for reading; a new project
# starts without it, so its traceability check covers only the project's own requirements.
EXAMPLE_FILES=(
  docs/design/HLD-order-discount.md
  docs/design/TECH-order-discount.md
  src/main/java/com/example/DiscountCalculator.java
  src/test/java/com/example/DiscountCalculatorTest.java
)

if [[ ! -d "$KIT_DIR" ]]; then
  echo "Unknown stack-kit: $KIT (looked in $KIT_DIR)" >&2
  exit 1
fi

mkdir -p "$TARGET"

core_items=(docs .claude scripts SDD_PIPELINE.md)
# The core .github holds a GitHub Actions gate and PR template; kits that ship their own CI
# for another platform (e.g. .gitlab-ci.yml) bring their own equivalents instead.
if [[ ! -f "$KIT_DIR/.gitlab-ci.yml" ]]; then
  core_items+=(.github)
fi

for item in "${core_items[@]}"; do
  cp -R "$ROOT/$item" "$TARGET/"
done

# Copy the kit, leaving out installed dependencies and local build/test output.
tar -C "$KIT_DIR" \
  --exclude=./node_modules --exclude=./target --exclude=./playwright-report --exclude=./test-results \
  -cf - . | tar -C "$TARGET" -xf -

for f in "${EXAMPLE_FILES[@]}"; do
  rm -f "$TARGET/$f"
done

echo "Bootstrapped '$KIT' kit into $TARGET"
if [[ -d "$TARGET/.git" ]]; then
  echo "Next: cd $TARGET, review, commit."
else
  echo "Next: cd $TARGET && git init"
fi
