# Database & Entity-Relationship (ER) Design Template

*   **Author:** [Your Name / Team]
*   **Status:** [Draft / In-Review / Approved]
*   **Date:** [YYYY-MM-DD]
*   **Associated Technical Design (TECH):** [Link to TECH-xxx.md]
*   **Tier:** [Typically 2 — ER docs are usually reserved for schema-changing work. See `SDD_PIPELINE.md` §Tiers.]

---

## 1. Introduction & Storage Requirements
A brief summary of the data storage requirements, database systems selected, and why they were chosen (e.g., PostgreSQL for relational transactions, Redis for caching, MongoDB for semi-structured logs).

---

## 2. Entity-Relationship Diagram (ERD)
The logical and physical relationships between major entities in the system. Use Mermaid's `erDiagram` syntax.

```mermaid
erDiagram
    %% Entities and Fields
    CUSTOMERS ||--o{ ORDERS : "places"
    ORDERS ||--|{ ORDER_ITEMS : "contains"
    PRODUCTS ||--o{ ORDER_ITEMS : "ordered in"

    CUSTOMERS {
        UUID id PK
        varchar email UK "Not Null"
        varchar first_name
        varchar last_name
        timestamp created_at
    }

    ORDERS {
        UUID id PK
        UUID customer_id FK "Not Null"
        varchar status "Not Null"
        numeric total_amount "Not Null, 12,2"
        timestamp order_date
    }

    ORDER_ITEMS {
        UUID id PK
        UUID order_id FK "Not Null"
        UUID product_id FK "Not Null"
        integer quantity "Not Null"
        numeric unit_price "Not Null, 12,2"
    }

    PRODUCTS {
        UUID id PK
        varchar sku UK "Not Null"
        varchar name "Not Null"
        numeric price "Not Null, 12,2"
        integer stock_quantity "Not Null"
    }
```

---

## 3. Data Dictionary & Table Schemas
Detail every table, column, data type, default values, and constraints.

### 3.1 Table: `customers`
Stores registered users/customers.

*   **Primary Key:** `id` (UUID)
*   **Constraints:**
    *   `uk_customers_email`: Unique constraint on `email`.

| Column | Data Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `UUID` | No | `gen_random_uuid()` | Unique identifier of the customer |
| `email` | `VARCHAR(255)` | No | None | Customer's email address |
| `first_name` | `VARCHAR(100)` | Yes | `NULL` | Customer's first name |
| `last_name` | `VARCHAR(100)` | Yes | `NULL` | Customer's last name |
| `created_at` | `TIMESTAMP` | No | `CURRENT_TIMESTAMP` | Row creation timestamp |

### 3.2 Table: `orders`
Stores order headers.

*   **Primary Key:** `id` (UUID)
*   **Foreign Keys:**
    *   `fk_orders_customer_id`: `customer_id` -> `customers(id)` ON DELETE RESTRICT

| Column | Data Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `UUID` | No | `gen_random_uuid()` | Unique order identifier |
| `customer_id` | `UUID` | No | None | Customer who placed the order |
| `status` | `VARCHAR(50)` | No | `'PENDING'` | State: `PENDING`, `PAID`, `SHIPPED`, `CANCELLED` |
| `total_amount` | `NUMERIC(12,2)`| No | `0.00` | Total cost of order |
| `order_date` | `TIMESTAMP` | No | `CURRENT_TIMESTAMP` | Date and time order was placed |

### 3.3 Table: `order_items`
Stores items within each order.

*   **Primary Key:** `id` (UUID)
*   **Foreign Keys:**
    *   `fk_items_order_id`: `order_id` -> `orders(id)` ON DELETE CASCADE
    *   `fk_items_product_id`: `product_id` -> `products(id)` ON DELETE RESTRICT

---

## 4. Key Access Patterns & Indexing Strategy
Identify the primary queries the application will run and design the index layout to minimize query latency.

### 4.1 Index Definitions
| Table | Index Name | Columns Covered | Index Type | Purpose / Query Target |
| :--- | :--- | :--- | :--- | :--- |
| `orders` | `idx_orders_customer_date`| `(customer_id, order_date DESC)`| B-TREE | Fetching a customer's order history, newest first |
| `order_items`| `idx_items_order_id` | `(order_id)` | B-TREE | Joining items of a specific order |
| `products` | `idx_products_sku` | `(sku)` | HASH | Direct O(1) product lookups by SKU code |

---

## 5. Caching Layer & NoSQL Structures
Detail how caching is structured to optimize reads or store transient state.

### 5.1 Redis Cache Design
*   **Strategy:** Cache-Aside pattern.
*   **Serialization:** JSON format.

| Cache Key Pattern | Data Stored | TTL (Seconds) | Eviction Trigger |
| :--- | :--- | :--- | :--- |
| `product:details:{sku}` | Complete product detail JSON | `86400` (24h) | Product inventory update or price change |
| `customer:session:{token}`| Customer profile & permissions | `1800` (30m) | User logs out or updates profile |

---

## 6. Data Integrity, Triggers, & Constraints
*   **Cascading Rules:** On customer delete, reject the deletion if orders exist (`ON DELETE RESTRICT`). On order delete, cascade-delete all order items (`ON DELETE CASCADE`).
*   **Check Constraints:**
    *   `chk_order_items_qty`: `quantity > 0`
    *   `chk_orders_amount`: `total_amount >= 0.00`
*   **Triggers:**
    *   `tg_update_timestamp`: Automatically updates `updated_at` on updates.

---

## 7. Security, Privacy & Compliance (GDPR/PII)
*   **Column Encryption:** Customer fields such as passwords must be salted and hashed (e.g., BCrypt).
*   **Row-Level Security (RLS):** Ensure tenant/customer separation at database level if multi-tenant.
*   **Data Masking:** Mask phone numbers and emails in database logs or analytics replicas.

---

## 8. Database Migrations & Version Control
Explain how schema changes are delivered and rolled back.

### 8.1 Migration Directory Structure
```
src/main/resources/db/migration/
├── V1__init_schema.sql
├── V2__add_index_to_orders.sql
└── U2__remove_index_from_orders.sql  (Rollback script if using liquibase/custom engine)
```

### 8.2 TDD Database Testing Integration
To prevent SQL syntax and database constraint bugs from reaching production:
1.  **Flyway Verification Test:** Write a unit/integration test that boots up Flyway migrations against an in-memory database (e.g., H2) or a local container (Testcontainers) on every build (`mvn test`).
2.  **Schema Match Verification:** Write a test asserting that repository layer queries are fully compatible with the schema generated by the Flyway scripts.
3.  **Zero-Downtime Deployment Check:** Verify that forward migrations can run *before* code updates without blocking active production instances (e.g., make all new columns nullable in step 1, backfill, and then restrict in step 2).
