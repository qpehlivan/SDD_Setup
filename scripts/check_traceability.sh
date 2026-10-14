#!/usr/bin/env bash
# Checks the HLD -> TECH RTM -> test chain described in CONSTITUTION.md §2.
#   - every HLD-<section>.<n> defined in docs/design/HLD-*.md must appear in an RTM row
#     in some docs/design/TECH-*.md
#   - every RTM row's Test ID(s) must exist as an actual test
#   - every test that declares an HLD ID must reference a defined one
#
# Test ID formats (one per stack-kit; anything in backticks containing '#' is a Test ID):
#   java-maven:     `ClassName#methodName`
#                   test: @DisplayName("HLD-x.y: ...") on method methodName in ClassName.java
#   playwright-ts:  `file.spec.ts#test title`
#                   test: test('HLD-x.y: test title', ...) in file.spec.ts, where HLD-x.y is
#                   the RTM row's own ID (checked, so a test can't drift to another requirement)
#
# Tests are searched for anywhere in the repo (so this works both in the template repo,
# where tests live under stack-kits/<kit>/, and in a bootstrapped project, where they live
# at the root), skipping build output and dependencies.
#
# This is intentionally regex-based, not a real markdown/AST parser — good enough for a
# personal template, not meant to survive adversarial formatting.
set -uo pipefail

DOCS_DIR="docs/design"
fail=0

shopt -s nullglob

hld_files=("$DOCS_DIR"/HLD-*.md)
tech_files=("$DOCS_DIR"/TECH-*.md)

if [ ${#hld_files[@]} -eq 0 ] && [ ${#tech_files[@]} -eq 0 ]; then
  echo "No HLD/TECH docs found under $DOCS_DIR — nothing to check (Tier 0 change?)."
  exit 0
fi

# Lists source files of one extension, skipping dependency and build-output folders.
find_sources() {
  find . \( -name .git -o -name node_modules -o -name target -o -name build \
            -o -name playwright-report -o -name test-results \) -prune \
         -o -type f -name "$1" -print
}

defined_ids=$(grep -hoE 'HLD-[0-9]+\.[0-9]+' "${hld_files[@]}" 2>/dev/null | sort -u)

echo "== Defined HLD requirement IDs =="
echo "${defined_ids:-<none>}"
echo

echo "== Checking RTM rows in TECH docs =="
covered_ids=""
for f in "${tech_files[@]}"; do
  while IFS= read -r line; do
    [[ "$line" == *HLD-*  && "$line" == *'`'*'#'*'`'* ]] || continue
    row_id=$(echo "$line" | grep -oE 'HLD-[0-9]+\.[0-9]+' | head -1)
    [ -n "$row_id" ] || continue
    covered_ids="$covered_ids $row_id"

    if ! echo "$defined_ids" | grep -qx "$row_id"; then
      echo "::error file=$f::RTM references $row_id, which is not defined in any HLD doc."
      fail=1
    fi

    # One Test ID per output line, so Playwright titles with spaces survive.
    while IFS= read -r test_id; do
      [ -n "$test_id" ] || continue
      container="${test_id%%#*}"
      name="${test_id#*#}"

      if [[ "$container" == *.spec.ts || "$container" == *.test.ts ]]; then
        # playwright-ts: container is a spec file name, name is the title after "HLD-x.y: "
        test_file=$(find_sources "$(basename "$container")" | head -1)
        if [ -z "$test_file" ]; then
          echo "::error file=$f::RTM row $row_id names test $test_id but no $container exists."
          fail=1
        elif ! grep -qF "${row_id}: ${name}" "$test_file"; then
          echo "::error file=$test_file::RTM row $row_id expects a test titled '${row_id}: ${name}' in $container, but it wasn't found."
          fail=1
        fi
      else
        # java-maven: container is a class name, name is the method name
        test_file=$(find_sources "${container}.java" | grep '/src/test/' | head -1)
        if [ -z "$test_file" ]; then
          echo "::error file=$f::RTM row $row_id names test $test_id but no $container.java exists under any src/test."
          fail=1
        elif ! grep -qE "\b${name}\s*\(" "$test_file"; then
          echo "::error file=$test_file::RTM row $row_id names test method $name but it wasn't found in $container.java."
          fail=1
        fi
      fi
    done < <(echo "$line" | grep -oE '`[^`#]+#[^`]+`' | tr -d '`')
  done < "$f"
done
echo "Covered: ${covered_ids:-<none>}"
echo

echo "== Checking every defined HLD requirement has RTM coverage =="
for id in $defined_ids; do
  if ! echo " $covered_ids " | grep -q " $id "; then
    echo "::error file=$DOCS_DIR::HLD requirement $id has no RTM row in any TECH doc."
    fail=1
  fi
done
echo

echo "== Checking HLD IDs declared by tests are defined =="
declared_ids=$(
  {
    find_sources '*.java' | xargs -r grep -hoE '@DisplayName\("HLD-[0-9]+\.[0-9]+'
    find_sources '*.spec.ts' | xargs -r grep -hoE "['\"\`]HLD-[0-9]+\.[0-9]+:"
    find_sources '*.test.ts' | xargs -r grep -hoE "['\"\`]HLD-[0-9]+\.[0-9]+:"
  } 2>/dev/null | grep -oE 'HLD-[0-9]+\.[0-9]+' | sort -u
)
for id in $declared_ids; do
  if ! echo "$defined_ids" | grep -qx "$id"; then
    echo "::error::A test declares $id, which is not defined in any HLD doc."
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  echo
  echo "Traceability check FAILED."
  exit 1
fi

echo
echo "Traceability check passed."
