# 🏗️ SDD_Setup: Software Design & Development Bootstrap Template

[![Java Version](https://img.shields.io/badge/Java-19+-orange.svg)](https://jdk.java.net/)
[![Maven](https://img.shields.io/badge/Maven-3.x-blue.svg)](https://maven.apache.org/)
[![TDD Stack](https://img.shields.io/badge/Testing-JUnit5%20%7C%20Mockito%20%7C%20AssertJ-green.svg)](https://junit.org/junit5/)
[![License](https://img.shields.io/badge/License-MIT-purple.svg)](LICENSE)

An end-to-end blueprint and code starter designed to transition systematically from **Business Requirements** to a production-ready, heavily-tested **Implementation** via Test-Driven Development (TDD).

This repository is configured as a **Git Template Repository**. You can clone or instantiate it to start any new Java/Maven project with standard SDD pipelines and testing stacks pre-configured.

---

## 🏛️ The SDD Pipeline

Each feature in your project's lifecycle travels through three clean, focused phases:

```
┌─────────────────────────────────┐
│     1. High-Level Design        │ ◄── [docs/design/TEMPLATE_HLD.md]
│     (Business Requirements)     │     What & Why (User journeys, Scope, KPIs)
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│     2. Technical Design         │ ◄── [docs/design/TEMPLATE_TECH.md] & [TEMPLATE_ER.md]
│   (Engineering Requirements)    │     How (Architecture, APIs, DB Schemas, Indexes)
└────────────────┬────────────────┘
                 │
                 ▼
┌─────────────────────────────────┐
│       3. Implementation         │ ◄── [src/main/java] & [src/test/java]
│        (following TDD)          │     Delivery (Red-Green-Refactor testing cycle)
└─────────────────────────────────┘
```

---

## 🚀 Key Features

*   **Integrated Design Templates:** Up-to-date templates for High-Level Design, Technical/Engineering Design, and database Entity-Relationship Modeling (with full Mermaid.js diagram examples).
*   **TDD Setup Out-of-the-box:** Pre-configured `pom.xml` including:
    *   **JUnit 5** (Jupiter engine for execution)
    *   **Mockito** (Core & JUnit Jupiter mock extension)
    *   **AssertJ** (For descriptive, readable test assertions)
*   **Surefire & Failsafe Plugins:** Automatic separation of Unit Tests (`mvn test`) and Integration Tests (`mvn verify`).
*   **Centralized Playbook:** Full, hands-on, runnable TDD walkthrough inside `SDD_PIPELINE.md`.

---

## 🛠️ Quick Start & Usage

### 1. Create Your Project Repository
1.  Click the green **"Use this template"** button at the top of this GitHub repository page (if private, ensure you are logged in).
2.  Name your new repository (e.g., `MyAwesomeProject`).
3.  Clone your new repository to your local workspace:
    ```bash
    git clone https://github.com/your-username/MyAwesomeProject.git
    ```

### 2. Configure Your Project
1.  Open `pom.xml` in your IDE.
2.  Update the `<groupId>`, `<artifactId>`, and `<name>` tags:
    ```xml
    <groupId>com.yourcompany</groupId>
    <artifactId>my-awesome-project</artifactId>
    <name>MyAwesomeProject</name>
    ```

### 3. Start the SDD & TDD Cycle
To implement a new feature:
1.  **Checkout a branch:** `git checkout -b feature/my-new-feature`
2.  **Design (Phase 1 & 2):** Copy `docs/design/TEMPLATE_HLD.md` and `TEMPLATE_TECH.md` to `docs/design/HLD-my-new-feature.md` and `TECH-my-new-feature.md`. Author your design.
3.  **TDD Execution (Phase 3):**
    *   Write your tests in `src/test/java/` (Red phase).
    *   Implement minimum code to pass in `src/main/java/` (Green phase).
    *   Clean and optimize your code (Refactor phase).
4.  **Verify & Push:** Ensure all tests pass with `mvn clean verify`, then open a Pull Request to merge your specifications and tested code into `main`.

---

## 📖 Deep-Dive Documentation

*   **[SDD_PIPELINE.md](SDD_PIPELINE.md):** The complete playbook detailing the philosophy, directory structures, branch lifecycle, and a step-by-step TDD calculator tutorial.
*   **[docs/design/TEMPLATE_HLD.md](docs/design/TEMPLATE_HLD.md):** Blueprint for business objectives, scope boundaries, and personas.
*   **[docs/design/TEMPLATE_TECH.md](docs/design/TEMPLATE_TECH.md):** Blueprint for system architecture, sequence flows, API tables, security configurations, and testing matrices.
*   **[docs/design/TEMPLATE_ER.md](docs/design/TEMPLATE_ER.md):** Standalone blueprint for database tables, keys, indexing strategies, caching structures, and migration rollback setups.

---

## 📄 License
This project is open-source and licensed under the [MIT License](LICENSE).
