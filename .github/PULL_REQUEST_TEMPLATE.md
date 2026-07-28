## Tier
<!-- Required. One of: 0 / 1 / 2. See SDD_PIPELINE.md §Tiers. -->
Tier: 0/1/2

## Design docs (Tier 1/2 only — delete this section for Tier 0)
- [ ] HLD linked: `docs/design/HLD-___.md`
- [ ] TECH linked: `docs/design/TECH-___.md`
- [ ] ER linked (if schema changed): `docs/design/ER-___.md`

## Traceability & verification
- [ ] Every RTM row in the TECH doc has a corresponding test (Test ID matches an actual test method).
- [ ] `scripts/check_traceability.sh` passes locally.
- [ ] Stack-kit build/tests pass locally (e.g. `mvn -q verify` from the relevant `stack-kits/<kit>/`).

## Summary
<!-- What changed and why, in a sentence or two. -->
