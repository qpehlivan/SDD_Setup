# Technical Design Document (TDD) / Engineering Requirements: [Feature/System Name]

*   **Author:** [Your Name / Team]
*   **Status:** [Draft / In-Review / Approved]
*   **Tier:** [1 / 2 — carried over from the HLD. Tier 1 may skip §§6-8, 10-11 if not applicable.]
*   **Date:** [YYYY-MM-DD]
*   **HLD Reference:** [Link to HLD-xxx.md]
*   **ERD/Database Reference:** [Link to ER-xxx.md if database alterations are extensive]
*   **Target Release Version:** [vX.Y.Z]

---

## 1. Executive Summary & Technical Scope
Provide a brief technical overview of the system/feature. What are the key technical challenges, design goals, and general architectural approach?

### 1.1 In-Scope Technical Components
*   List of services, modules, endpoints, or databases to be modified or created.

### 1.2 Out-of-Scope Technical Components
*   List of services, modules, or databases that are untouched but relevant for context.

### 1.3 Requirements Traceability Matrix (RTM)
Verify that every requirement from the HLD has a corresponding technical design element AND a
named test. `scripts/check_traceability.sh` fails the build if a row here has no matching test
(by Test ID) in `src/test`, or if a test claims an HLD Req ID that isn't listed here.

| HLD Req ID | Description | TECH Component/Module | Technical Approach | Test ID(s) |
| :--- | :--- | :--- | :--- | :--- |
| **HLD-1.1** | Enforce strong passwords | `AuthService` class | Inject a regex-based validation utility with robust exception throwing. | `AuthServiceTest#rejectsWeakPassword` |
| **HLD-1.2** | Send verification email | `NotificationWorker` | Produce `USER_REGISTERED` event to Kafka; consumer sends email. | `NotificationWorkerTest#sendsVerificationEmailOnRegistration` |

---

## 2. System Architecture & Component Design
Describe the high-level system components, their responsibilities, boundaries, and communication patterns.

### 2.1 Component Diagram
Use Mermaid.js to illustrate the system boundary and components.

```mermaid
graph TD
    User([User Client]) --> Gateway[API Gateway / Load Balancer]
    Gateway --> ServiceA[Main Business Service]
    ServiceA --> Cache[(Redis Cache)]
    ServiceA --> DB[(Primary Database)]
    ServiceA --> MsgQueue[[Message Broker]]
    MsgQueue --> ServiceB[Async Worker Service]
```

### 2.2 Technology Stack Selection
| Component | Technology | Version | Reason for Choice / Alternatives Considered |
| :--- | :--- | :--- | :--- |
| **Backend Service** | Java / Spring Boot | 19 / 3.x | Matches existing tech stack, robust ecosystem |
| **Database** | PostgreSQL | 15 | Strong ACID compliance, rich indexing, JSONB support |
| **Cache** | Redis | 7.x | Sub-millisecond latency, pub-sub support |

---

## 3. Data Modeling & Schema Integration
*If schema changes are small, design them here. If schema changes are extensive, complete a separate `TEMPLATE_ER.md` and link it here.*

### 3.1 Entity-Relationship Diagram (ERD)
Include a detailed ERD using Mermaid's `erDiagram` syntax.

```mermaid
erDiagram
    USERS {
        UUID id PK
        varchar email UK "Not Null"
        varchar password_hash "Not Null"
        timestamp created_at
        timestamp updated_at
    }
    
    ORDERS {
        UUID id PK
        UUID user_id FK "Not Null"
        varchar status "PENDING, PAID, SHIPPED, CANCELLED"
        numeric total_amount "12,2 decimal"
        timestamp created_at
    }
    
    ORDER_ITEMS {
        UUID id PK
        UUID order_id FK "Not Null"
        UUID product_id FK "Not Null"
        integer quantity "Positive"
        numeric price_per_unit "12,2 decimal"
    }

    USERS ||--o{ ORDERS : "places"
    ORDERS ||--|{ ORDER_ITEMS : "contains"
```

---

## 4. API Specifications & Interface Design
Define all public-facing and internal service contracts.

### 4.1 REST Endpoints
#### `POST /api/v1/orders`
Creates a new order for the authenticated user.

*   **Request Headers:**
    *   `Authorization: Bearer <JWT>`
    *   `Content-Type: application/json`

*   **Request Body:**
    ```json
    {
      "items": [
        {
          "product_id": "d3b07384-d113-11ec-9d64-0242ac120002",
          "quantity": 2
        }
      ]
    }
    ```

*   **Response (201 Created):**
    ```json
    {
      "order_id": "e4f18495-d113-11ec-9d64-0242ac120002",
      "status": "PENDING",
      "total_amount": 59.98,
      "created_at": "2026-07-26T15:30:00Z"
    }
    ```

*   **Standard Error Schema (400 Bad Request):**
    ```json
    {
      "timestamp": "2026-07-26T15:30:05Z",
      "status": 400,
      "error": "Bad Request",
      "code": "OUT_OF_STOCK",
      "message": "The product with ID d3b07384-d113-11ec-9d64-0242ac120002 is out of stock.",
      "path": "/api/v1/orders"
    }
    ```

### 4.2 Event-Driven Interfaces (Async Messaging)
*   **Topic/Queue:** `order.created`
*   **Producer:** `order-service`
*   **Consumers:** `notification-service`, `inventory-service`
*   **Payload Schema:**
    ```json
    {
      "event_id": "f5a09595-d113-11ec-9d64-0242ac120002",
      "event_type": "ORDER_CREATED",
      "timestamp": "2026-07-26T15:30:01Z",
      "data": {
        "order_id": "e4f18495-d113-11ec-9d64-0242ac120002",
        "user_id": "c1c06272-d113-11ec-9d64-0242ac120002",
        "amount": 59.98
      }
    }
    ```

---

## 5. System Sequence Flows
Show the dynamic behavior and runtime interactions for critical use cases.

```mermaid
sequenceDiagram
    autonumber
    actor User as End User
    participant App as Frontend App
    participant Auth as Auth Service
    participant API as Order API
    participant DB as Orders DB

    User->>App: Click 'Place Order'
    App->>Auth: Validate JWT Session
    Auth-->>App: Token Valid
    App->>API: POST /api/v1/orders (JWT)
    activate API
    API->>API: Validate input & stock
    API->>DB: Begin Transaction & Save Order
    DB-->>API: Success
    API-->>App: Order Created (201)
    deactivate API
    App-->>User: Show Confirmation Screen
```

---

## 6. Security, Authorization & Privacy
*   **Authentication:** JWT with RS256 signing, stored in HTTP-only secure cookies.
*   **Authorization:** Role-Based Access Control (RBAC) (e.g., `ROLE_USER`, `ROLE_ADMIN`).
*   **Data Protection:**
    *   Transit: TLS 1.3 forced on all connections.
    *   Rest: AES-256 for sensitive columns (e.g., tax IDs, direct personal information).
*   **Compliance:** Anonymization/GDPR "right to be forgotten" handled via soft-deletes and hard anonymization scripts.

---

## 7. Scalability, Performance & Reliability (NFR Implementation)
*   **Rate Limiting:** IP-based and User-id based token bucket rate limiting on `/orders` (max 10 requests/min).
*   **Circuit Breakers:** Resilience4j on external Payment Gateway integration (failover to queue after 5 consecutive timeouts).
*   **Load Strategy:** Read replicas for heavy reporting queries; Redis cache for product details.

---

## 8. Monitoring, Metrics & Observability
*   **Logging:** Structured JSON logging. Sensitive fields (passwords, tokens) must be masked.
*   **Metrics:** Prometheus exporter tracking HTTP request counts, durations (p50, p90, p99), database connection pool health.
*   **Tracing:** OpenTelemetry span propagation across services.

---

## 9. Test & Verification Plan (TDD Alignment)
Use this section to plan out your TDD tests BEFORE writing code. Every test method here must
match a Test ID in the §1.3 RTM, and its `@DisplayName` in code must be prefixed with the HLD
Req ID it satisfies, e.g. `@DisplayName("HLD-1.1: rejects password shorter than 8 characters")`.

### 9.1 Unit Test Layout
| HLD Req ID | Target Class | Test Case Behavior Description | Input | Expected Output/Side-Effect |
| :--- | :--- | :--- | :--- | :--- |
| **HLD-1.1** | `OrderService` | Should throw exception if stock is unavailable | `productId`, `qty=5` | Throws `OutOfStockException` |
| **HLD-1.1** | `OrderService` | Should calculate tax accurately | `subtotal=100.0` | Returns tax of `8.0` (8% tax rate) |

### 9.2 Integration & Mocking Plan
*   **External Mocks:** WireMock for the payment processor gateway API.
*   **Database Testing:** Use `@SpringBootTest` with `Testcontainers` spinning up a real, temporary PostgreSQL database to ensure SQL schema compatibility.

---

## 10. Database Migration & Rollback Strategy
*   **Migration Tool:** Flyway or Liquibase.
*   **Forward Schema Migration:** `V2__create_orders_table.sql`
*   **Rollback Strategy:** Schema rollback scripts or active field deprecation (to avoid downtime).
*   **Data Backfill Strategy:** If moving data, backfill in batches of 1000 rows.

---

## 11. Risks, Trade-offs & Alternatives
*   **Alternative 1 (NoSQL for Orders):** Considered MongoDB. Rejected because transactional ACID multi-table joins are highly critical for core financial ledger accuracy.
*   **Risk:** External payment gateway latency. Mitigation: Async callbacks and status polling.
