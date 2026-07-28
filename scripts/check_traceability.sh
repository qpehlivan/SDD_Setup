#!/usr/bin/env bash
# Checks the HLD -> TECH RTM -> test chain described in CONSTITUTION.md §2.
#   - every HLD-<section>.<n> defined in docs/design/HLD-*.md must appear in an RTM row
#     in some docs/design/TECH-*.md
#   - every RTM row's Test ID(s) must exist as an actual test method under stack-kits/*/src/test
#   - every test's @DisplayName("HLD-x.y: ...") prefix must reference a defined HLD ID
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

    test_ids=$(echo "$line" | grep -oE '`[A-Za-z0-9_]+#[A-Za-z0-9_]+`' | tr -d '`')
    for test_id in $test_ids; do
      class="${test_id%%#*}"
      method="${test_id##*#}"
      test_file=$(find stack-kits -type f -path "*/src/test/*/${class}.java" 2>/dev/null | head -1)
      if [ -z "$test_file" ]; then
        echo "::error file=$f::RTM row $row_id names test $test_id but no $class.java exists under any stack-kit's src/test."
        fail=1
      elif ! grep -qE "\b${method}\s*\(" "$test_file"; then
        echo "::error file=$test_file::RTM row $row_id names test method $method but it wasn't found in $class.java."
        fail=1
      fi
    done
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

echo "== Checking test @DisplayName HLD references are defined =="
display_name_ids=$(grep -rhoE '@DisplayName\("HLD-[0-9]+\.[0-9]+' stack-kits --include="*.java" 2>/dev/null | grep -oE 'HLD-[0-9]+\.[0-9]+' | sort -u)
for id in $display_name_ids; do
  if ! echo "$defined_ids" | grep -qx "$id"; then
    echo "::error::A test's @DisplayName claims $id, which is not defined in any HLD doc."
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
