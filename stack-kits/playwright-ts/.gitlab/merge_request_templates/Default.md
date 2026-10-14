## Tier
<!-- Required. One of: 0 / 1 / 2. See SDD_PIPELINE.md §Tiers. Keep it on its own line. -->
Tier: 0/1/2

## Design docs (Tier 1/2 only — delete this section for Tier 0)
- [ ] HLD linked: `docs/design/HLD-___.md`
- [ ] TECH linked: `docs/design/TECH-___.md`

## Traceability & verification
- [ ] Every RTM row in the TECH doc has a test titled `HLD-x.y: <title>` in the named spec file.
- [ ] `./scripts/check_traceability.sh` passes locally.
- [ ] `npm run verify` passes locally.

## Summary
<!-- What changed and why, in a sentence or two. -->
