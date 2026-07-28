# High-Level Design (HLD): Order Discount Calculator

*   **Author:** Atilla
*   **Status:** Approved
*   **Tier:** 1
*   **Date:** 2026-07-28
*   **Target Release Milestone:** Pipeline dry-run example (M6)
*   **Product Spec Link:** N/A — worked example for the SDD pipeline itself

> Example doc used to dry-run the v2 pipeline end-to-end (HLD → TECH → TDD, with
> traceability). Treat it as a template usage sample, not a real product requirement.

---

## 1. Executive Summary
Orders need a simple, consistent bulk-discount rule applied at checkout: large orders get a
discount, small orders don't. This is deliberately small in scope — it exists to exercise
the pipeline end-to-end, not to model a real pricing engine.

---

## 2. Business Objectives & Success Metrics
*   **Objective 1 (Primary):** Apply a predictable, testable discount rule to order totals.
*   **Key Performance Indicators (KPIs):**
    *   **KPI-1:** Discount calculation is 100% deterministic for a given input (no flakiness).

---

## 3. Scope Boundary

### 3.1 In-Scope (Phase 1 / MVP)
*   **HLD-3.1:** Orders strictly over $100.00 receive a flat 10% discount off the total.
*   **HLD-3.2:** Orders of $100.00 or less receive no discount.

### 3.2 Out-of-Scope (Deferred to Later Phases)
*   Tiered/graduated discount bands, coupon codes, membership-based discounts.

---

## 4. User Personas & Core Journeys
N/A at Tier 1 — no new user-facing flow, this is a pure calculation rule used by existing
checkout code.

---

## 5. Non-Functional Requirements (NFRs)
*   **Correctness:** Discount math must be exact to the cent (no floating-point drift beyond
    standard `double` rounding for this example scope).

---

## 6. Assumptions, Risks & Dependencies
N/A at Tier 1 — no external dependency, no rollout risk beyond the calculation itself.

---

## 7. Open Questions & Key Decisions Needed
None — scope is fully resolved for this example.

---

## 8. Appendix & References
N/A.
