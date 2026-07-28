# Technical Design Document: Order Discount Calculator

*   **Author:** Atilla
*   **Status:** Approved
*   **Tier:** 1
*   **Date:** 2026-07-28
*   **HLD Reference:** [docs/design/HLD-order-discount.md](HLD-order-discount.md)
*   **ERD/Database Reference:** N/A — no schema change
*   **Target Release Version:** N/A — pipeline dry-run example

---

## 1. Executive Summary & Technical Scope

### 1.1 In-Scope Technical Components
*   `com.example.DiscountCalculator` (new class), stack-kit `java-maven`.

### 1.2 Out-of-Scope Technical Components
*   Checkout service integration (out of scope for this example — this doc only covers the
    calculator itself).

### 1.3 Requirements Traceability Matrix (RTM)

| HLD Req ID | Description | TECH Component/Module | Technical Approach | Test ID(s) |
| :--- | :--- | :--- | :--- | :--- |
| **HLD-3.1** | 10% discount above $100 | `DiscountCalculator.calculateTotal` | If `amount > 100.0`, return `amount * 0.90`. | `DiscountCalculatorTest#appliesTenPercentDiscountAboveThreshold` |
| **HLD-3.2** | No discount at/below $100 | `DiscountCalculator.calculateTotal` | Else return `amount` unchanged. | `DiscountCalculatorTest#appliesNoDiscountAtOrBelowThreshold` |

---

## 2. System Architecture & Component Design
N/A at Tier 1 — single pure function, no new component boundary.

---

## 3. Data Modeling & Schema Integration
N/A — no persistence involved.

---

## 4. API Specifications & Interface Design
`public double calculateTotal(double amount)` on `DiscountCalculator`. No external API surface
for this example.

---

## 5. System Sequence Flows
N/A at Tier 1 — no multi-component interaction.

---

## 9. Test & Verification Plan (TDD Alignment)

### 9.1 Unit Test Layout
| HLD Req ID | Target Class | Test Case Behavior Description | Input | Expected Output/Side-Effect |
| :--- | :--- | :--- | :--- | :--- |
| **HLD-3.1** | `DiscountCalculator` | Applies 10% discount when amount is above $100 | `120.00` | `108.00` |
| **HLD-3.2** | `DiscountCalculator` | Applies no discount when amount is $100 or below | `80.00` | `80.00` |

### 9.2 Integration & Mocking Plan
N/A — no external collaborators to mock.

---

## 11. Risks, Trade-offs & Alternatives
None material at this scope.
