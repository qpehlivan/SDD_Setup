# SDD Playbook: End-to-End Pipeline & Template Guide (Approach A)

This playbook establishes the blueprint and guidelines for your **Software Design & Development (SDD) Pipeline**. It details how to systematically transition from a Business Concept (HLD) to a secure, performant Engineering Design (TECH/ER) and finally to a production-ready, highly-tested Implementation following **Test-Driven Development (TDD)**.

---

## 🏛️ Pipeline Overview (The SDD Flow)

```
       Phase 1: High-Level Design (HLD)
     ┌──────────────────────────────────┐
     │      Business & Product Specs     │ ◄── Focus: "What & Why" (Goal, KPIs, Scope, Journeys)
     └────────────────┬─────────────────┘
                      │
                      ▼
       Phase 2: Technical & ER Design (TECH)
     ┌──────────────────────────────────┐
     │     Engineering Specifications   │ ◄── Focus: "How" (Architecture, APIs, Schemas, Security)
     └────────────────┬─────────────────┘
                      │
                      ▼
       Phase 3: TDD Implementation
     ┌──────────────────────────────────┐
     │      Red-Green-Refactor Cycle    │ ◄── Focus: "Execution" (Write tests first, pass, clean)
     └──────────────────────────────────┘
```

---

## 📦 Repository Strategy: Approach A (The Git Template)

To maintain maximum velocity and prevent documentation drift, this project uses **Approach A: The Git Template Repository model**. 

Under this model, **`SDD_Setup` is your root template repository**. Your design documents (HLDs, TECHs, ERDs) live directly inside the active codebase of each individual project. This guarantees that your technical specs are version-controlled alongside the code that implements them.

### 📂 Directory Structure of a Project Created from `SDD_Setup`
```
Your_Project_Root/
├── pom.xml                      # Maven project configuration with test dependencies [CONFIGURED]
├── docs/                        # Project Documentation repository
│   └── design/
│       ├── TEMPLATE_HLD.md      # Template for Phase 1 (Business Design)
│       ├── TEMPLATE_TECH.md     # Template for Phase 2 (Technical Design & Engineering)
│       └── TEMPLATE_ER.md       # Template for Database Design & ERDs
└── src/
    ├── main/java/               # Source code
    └── test/java/               # TDD Test Suite (mirrors main structure)
```

---

## 🗺️ How to Use This Setup Across Multiple Projects

Since this repository is a template, your active projects and `SDD_Setup` will live side-by-side in your workspace.

### 👥 Workspace Architecture
Keep your projects organized at the same directory level:
```
IdeaProjects/ (or your workspace directory)
├── SDD_Setup/                   # Your central reference / playbook repo (This repo)
├── Project_Alpha/               # Active project 1 (cloned/created from SDD_Setup template)
└── Project_Beta/                # Active project 2 (cloned/created from SDD_Setup template)
```

### 🚀 Getting Started with a New Project
Follow these simple steps to spin up a new project using `SDD_Setup`:

#### Option 1: Via GitHub / GitLab (Highly Recommended)
1.  Push this `SDD_Setup` repository to your personal/team Git account.
2.  Go to repository settings in GitHub and check **"Template repository"**.
3.  Click **"Use this template"** -> **"Create a new repository"** to instantiate your new project (e.g., `Project_Alpha`).
4.  Clone your new project locally to the same workspace folder as `SDD_Setup`.
5.  Open `pom.xml` in your new project and rename `<artifactId>` and `<name>` to match your new project's name.

#### Option 2: Local Cloning (Offline Setup)
If you are working entirely locally, clone or copy the `SDD_Setup` folder directly:
```bash
# Copy SDD_Setup to a new folder at the same level
cp -r SDD_Setup Project_Alpha

# Navigate to the new project and initialize a clean git repository
cd Project_Alpha
rm -rf .git
git init
```

---

## 🌿 Git Branching, Lifecycle & PR Workflow for SDD

To enforce high-quality engineering and prevent breaking changes, follow this unified branching and Pull Request workflow for each new feature:

```
main       ─────────────────────────────────────────────────────────► [PROD / APPROVED]
             \                                                    / (Merge PR)
              \                                                  /
feature/xxx    └─── [Write HLD] ─── [Write TECH] ─── [TDD Cycle] ┘   [IN PROGRESS]
                      (Docs Only)         (ERDs / APIs)      (Red-Green-Refactor)
```

### 1. Create a Feature Branch
Always develop inside a dedicated branch checked out from `main`:
```bash
git checkout -b feature/user-registration
```

### 2. Write the High-Level Design (Phase 1)
*   Copy `docs/design/TEMPLATE_HLD.md` to `docs/design/HLD-user-registration.md`.
*   Fill out the executive summary, scope boundaries, and personas. 

### 3. Write the Technical & Database Design (Phase 2)
*   Copy `docs/design/TEMPLATE_TECH.md` to `docs/design/TECH-user-registration.md`.
*   If extensive database design is required, copy `docs/design/TEMPLATE_ER.md` to `docs/design/ER-user-registration.md` and link it in the TECH document.
*   Detail the API endpoints, sequence diagrams, and schema definitions.
*   *Recommended:* Push these document changes and open a **Design Review PR** to lock in technical decisions before writing code.

### 4. Execute Test-Driven Development (Phase 3)
*   Write a failing unit test (RED) in `src/test/java/`.
*   Implement the minimum source code (GREEN) in `src/main/java/` to pass the test.
*   Refactor (REFACTOR) to clean up code and tests while keeping tests green.
*   Commit your code in small, logical, self-contained commits.

### 5. Final Code Review & Merge
*   Open / complete the Pull Request.
*   Run full workspace standards (linting, static analysis, formatting, and `mvn test` verifying full coverage).
*   Merge `feature/user-registration` back into `main`. The `main` branch now contains both the source code and the verified design documentation matching that code perfectly.

---

## 🧪 Hands-On Tutorial: Running Your First TDD Loop

To verify your environment is working perfectly, complete this simple **Order Discount Calculator** exercise following TDD rules.

### Step A: Write a Failing Unit Test (RED)
Create `src/test/java/com/example/DiscountCalculatorTest.java`:

```java
package com.example;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import static org.assertj.core.api.Assertions.assertThat;

public class DiscountCalculatorTest {

    @Test
    @DisplayName("Should apply 10% discount when order amount is greater than $100")
    void shouldApplyTenPercentDiscountForHighValueOrders() {
        DiscountCalculator calculator = new DiscountCalculator();
        double discountedAmount = calculator.calculateTotal(120.00);
        assertThat(discountedAmount).isEqualTo(108.00); // 120 - 12 (10% off)
    }

    @Test
    @DisplayName("Should apply no discount when order amount is $100 or less")
    void shouldNotApplyDiscountForRegularOrders() {
        DiscountCalculator calculator = new DiscountCalculator();
        double discountedAmount = calculator.calculateTotal(80.00);
        assertThat(discountedAmount).isEqualTo(80.00);
    }
}
```

### Step B: Create a Class Stub to Compile (RED)
Create `src/main/java/com/example/DiscountCalculator.java`:

```java
package com.example;

public class DiscountCalculator {
    public double calculateTotal(double amount) {
        // Dummy implementation to allow compiling but trigger assertion failure
        return 0.0;
    }
}
```

### Step C: Run the Tests & See Them Fail
Run your tests. The build will compile successfully but fail the tests on the dummy return values (AssertionError), confirming your test engine is live and correct:
`mvn test`

### Step D: Write the Minimum Code to Pass (GREEN)
Update `src/main/java/com/example/DiscountCalculator.java`:

```java
package com.example;

public class DiscountCalculator {
    public double calculateTotal(double amount) {
        if (amount > 100.0) {
            return amount * 0.90; // Apply 10% discount
        }
        return amount;
    }
}
```

### Step E: Run Tests and Watch Them Pass
Run `mvn test` again. Your tests should now pass perfectly:
`mvn test`

### Step F: Clean Up and Refactor (REFACTOR)
Optimize your code (e.g., extract threshold limits and discount rates into static final constants) and re-run `mvn test` to ensure it stays green!
