# High-Level Design (HLD) Template: [Feature/System Name]

*   **Author:** [Your Name / Team]
*   **Status:** [Draft / In-Review / Approved]
*   **Tier:** [0 / 1 / 2 — see `SDD_PIPELINE.md` §Tiers. Tier 0 changes skip this doc entirely.]
*   **Date:** [YYYY-MM-DD]
*   **Target Release Milestone:** [e.g., Q3 MVP]
*   **Product Spec Link:** [Link to PM PRD/Brief]

> Every in-scope bullet under **§3 (Scope)** gets an ID: `HLD-3.<n>`; out-of-scope bullets
> don't. The numbered bullets are the concrete, testable
> requirements — Phase 2 (TECH) references them in its Requirements Traceability Matrix, and
> Phase 3 tests declare which one they satisfy. §2 objectives/KPIs are business outcomes
> (e.g. "+15% conversion") — they don't get IDs and don't need a matching test; they're
> measured after release, not proven by a unit test. If a requirement is ambiguous, write
> `[NEEDS CLARIFICATION: <question>]` inline instead of guessing — see `CONSTITUTION.md` §4.

---

## 1. Executive Summary
Provide a brief, 1-paragraph overview of the proposed feature or system. What core problem is it solving, who is the primary user, and what is the strategic value?

---

## 2. Business Objectives & Success Metrics
Define exactly *why* we are building this and how we will measure if we succeeded.

*   **Objective 1 (Primary):** [e.g., Increase user registration conversion by 15%]
*   **Objective 2 (Secondary):** [e.g., Reduce customer onboarding friction and manual support tickets]
*   **Key Performance Indicators (KPIs):**
    *   **KPI-1:** [e.g., Average sign-up completion time < 2 minutes]
    *   **KPI-2:** [e.g., Zero support tickets raised due to sign-up validation errors]

---

## 3. Scope Boundary
Establish clear boundaries to prevent scope creep during technical design and execution.

### 3.1 In-Scope (Phase 1 / MVP)
*   **HLD-3.1:** [e.g., User email registration, password strength enforcement]
*   **HLD-3.2:** [e.g., Basic profile creation and verification email]

### 3.2 Out-of-Scope (Deferred to Later Phases)
*   [e.g., Social login integration (Google, Apple) - planned for Phase 2]
*   [e.g., Auto-onboarding tutorials or walkthroughs]

---

## 4. User Personas & Core Journeys
Who are the key actors interacting with this system, and how do they move through it?

### 4.1 Target Personas
*   **Persona A (The Customer):** Tech-savvy, expects lightning-fast sign-ups and high privacy guarantees.
*   **Persona B (The Support Admin):** Needs back-office views to reset registrations or trace registration issues.

### 4.2 Use Cases & Expected Flows
| Actor/User | Use Case Description | Expected Business Flow |
| :--- | :--- | :--- |
| **Customer** | Registers a new account | Enters details -> Performs email double-opt-in -> Directed to profile onboarding |
| **Support Admin** | Retries a blocked verification | Searches customer -> Triggers manual verification email resend -> Success message |

### 4.3 High-Level Business Flow
Illustrate the business process flow using Mermaid.js.

```mermaid
graph TD
    Start([User Initiates Sign-Up]) --> Validate[Validate Input & Password Strength]
    Validate -- Valid --> CreateAccount[Create Account in Pending State]
    Validate -- Invalid --> ShowError[Show Clean Error Feedback]
    CreateAccount --> SendEmail[Send Verification Email]
    SendEmail --> OptIn{User Clicks Verification Link?}
    OptIn -- Yes --> Activate[Activate Account & Onboard]
    OptIn -- No (Expired) --> Resend[Show Resend Options]
```

---

## 5. Non-Functional Requirements (NFRs)
Define the non-functional constraints that the technical solution must adhere to.

*   **User Experience & Performance:** Average page response time under 1.5 seconds under standard load.
*   **Reliability & Availability:** 99.9% uptime for core user-facing sign-up flows.
*   **Compliance & Privacy:** Complete compliance with GDPR and CCPA (e.g., double opt-in required, clear consent checkboxes).
*   **Security Constraints:** Password fields must not be logged or exposed in transit. MFA-ready.

---

## 6. Assumptions, Risks & Dependencies
What factors must go right for this to succeed, and what are we doing to mitigate risks?

### 6.1 Assumptions
*   We assume our external email gateway (e.g., SendGrid) will maintain an uptime of >99.9%.
*   We assume standard legal terms are finalized and will not require code-level edits before release.

### 6.2 Risks & Mitigations
| Risk Description | Impact | Probability | Mitigation Strategy |
| :--- | :--- | :--- | :--- |
| Email gateway is rate-limited or fails | High | Medium | Implement retry queues and offline delivery fallback |
| User drops off during email opt-in step | Medium | High | Send auto-reminder email after 24 hours of inactivity |

---

## 7. Open Questions & Key Decisions Needed
Highlight items that must be resolved before proceeding to **Phase 2: Technical Design**.

1.  *Do we need to enforce SMS verification alongside email verification for Phase 1?* (Decision required by Product Owner by YYYY-MM-DD).
2.  *What is our retention policy for unverified/expired registration records?* (Under review by Compliance).

---

## 8. Appendix & References
*   **PRD:** [Link to Product Requirements Document]
*   **Figma Wireframes:** [Link to Figma Design Canvas]
*   **Compliance Guidelines:** [Link to Internal Data Governance Standards]
