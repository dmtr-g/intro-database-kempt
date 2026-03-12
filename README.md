# KEMPT Event Organiser — Database Design

A relational database designed and implemented for KEMPT, a small UK company that organises affordable kids' entertainment events. Built to replace a paper-based ledger that was causing data loss, duplication, and booking errors.

---

## What it does

The database manages customers, events, and bookings — including a many-to-many relationship between bookings and events (one booking can include multiple events; one event can appear in multiple bookings). Later extended to track which staff member runs each event and what prerequisites are needed. Built as the coursework for the Introduction to Databases module (Arden University).

---

## Diagrams

![Logical Model](diagrams/kempt-logical-model.png)

*Logical model — entities, attributes, and relationships before physical constraints were applied*

![Physical Model](diagrams/kempt-physical-model.png)

*Physical model — data types, primary/foreign keys, DEFAULT values, and constraints*

> **Platform used:** Oracle APEX (university-provided environment). The `schema.sql` file in this repo contains all SQL written during the project, including DDL, DML, and example queries.

---

## Stack

| Layer | Tech |
|---|---|
| Database | Oracle Database (via Oracle APEX); MySQL/MariaDB compatible version included |
| Query language | Oracle SQL / MySQL |
| Modelling | Logical and physical ER diagrams |
| Data | Imported from paper-based ledger (KEMPT's existing records) |

---

## How to run

### Oracle (original)

Requires Oracle Database or a free [Oracle APEX](https://apex.oracle.com) account.

1. Open the SQL Workshop in Oracle APEX (or any Oracle SQL client)
2. Run `schema.sql` — it creates all tables, inserts sample data, and includes example queries
3. Execute the SELECT queries at the bottom to verify the data loaded correctly

```sql
-- Quick check after running the script:
SELECT COUNT(*) FROM CUSTOMERS;   -- expects 3
SELECT COUNT(*) FROM EVENTS;      -- expects 4
SELECT COUNT(*) FROM BOOKINGS;    -- expects 3
```

### MySQL / MariaDB

A fully converted script is provided in `schema_mysql.sql` — no manual changes needed.

```bash
mysql -u your_user -p your_database < schema_mysql.sql
```

Or paste the contents of `schema_mysql.sql` directly into MySQL Workbench, DBeaver, or any MySQL client.

**Key differences from Oracle (already applied in `schema_mysql.sql`):**

| Oracle | MySQL |
|---|---|
| `VARCHAR2` | `VARCHAR` |
| `NUMBER` | `INT` or `DECIMAL` |
| `GENERATED ALWAYS AS IDENTITY` | `AUTO_INCREMENT` |
| `DEFAULT SYSDATE` | `DEFAULT (CURRENT_DATE)` |
| `DATE '2023-04-21'` | `'2023-04-21'` |
| `ALTER TABLE ADD column` | `ALTER TABLE ADD COLUMN column` |

---

## Database schema

```
CUSTOMERS
├── CUSTOMER_ID  (PK, auto-increment)
├── NAME
├── ADDRESS
└── MOBILE_NUMBER

EVENTS
├── EVENT_NUMBER     (PK)
├── EVENT_NAME
├── DESCRIPTION
├── LOCATION
├── APPROXIMATE_DURATION
├── PRICE_PER_CUSTOMER  (DEFAULT 4.00 — standard admission charge)
├── STAFF_MEMBER        (DEFAULT 'Mr. Johnny' — added in Task 2)
└── PREREQUISITE        (added in Task 2)

BOOKINGS
├── BOOKING_ID      (PK)
├── CUSTOMER_ID     (FK → CUSTOMERS)
├── BOOKING_DATE    (DEFAULT SYSDATE)
├── NUMBER_OF_BOOKINGS
└── TOTAL_COST      (DEFAULT 4.00)

EVENT_BOOKING  ← junction table (M:M between BOOKINGS and EVENTS)
├── BOOKING_ID    (PK, FK → BOOKINGS)
└── EVENT_NUMBER  (PK, FK → EVENTS)
```

---

## Design decisions

| Decision | Rationale |
|---|---|
| Separate CUSTOMERS table | Avoids repeating customer details across every booking; one record per customer linked by ID |
| Auto-generated CUSTOMER_ID | KEMPT's paper ledger had no unique customer identifier; a generated key avoids relying on name or phone as a unique field |
| Junction table EVENT_BOOKING | Required to resolve the many-to-many relationship between bookings and events cleanly |
| DEFAULT values on BOOKING_DATE and TOTAL_COST | Reduces manual entry errors; date defaults to today, cost defaults to the standard £4 admission charge |
| Free events (PRICE = 0) included in all bookings | Matches the business rule that all free events are automatically included with any booking |
| STAFF_MEMBER DEFAULT 'Mr. Johnny' | Business requirement from Task 2 — default staff member if not otherwise specified |

---

## SQL covered

- `CREATE TABLE` with primary keys, foreign keys, and constraints
- `GENERATED ALWAYS AS IDENTITY` for auto-incrementing IDs (Oracle)
- `DEFAULT` values on date and cost fields
- `ALTER TABLE` to add columns to existing tables
- `ALTER TABLE RENAME COLUMN` to fix a naming error post-creation
- `INSERT` with single-row and multi-row data entry
- `SELECT` with `JOIN`, `WHERE`, and date filtering
- `UPDATE` for price corrections
- `DELETE` with foreign key constraint management
- Aggregate queries: `COUNT`, `SUM` for statistics (total bookings and revenue)

---

## What I learned / Why I built this

This was my first full database project from scratch — starting with a real-world scenario (a paper ledger) and working through logical modelling, physical modelling, and actual implementation. The most important lesson was the difference between the logical model (what entities exist and how they relate) and the physical model (how you actually implement that with correct data types and constraints). The many-to-many relationship between bookings and events was the trickiest part — understanding why a direct link between the two tables doesn't work, and why a junction table is the right solution, was the key design insight from this module.

---

## Roadmap

- [x] Convert schema to MySQL-compatible syntax for broader compatibility (`schema_mysql.sql`)
- [ ] Add a View for total bookings and revenue per event
- [ ] Add a stored procedure to handle booking cancellation (cascade-safe)
- [ ] Add indexing on EVENT_NAME for faster search queries

---

## Author

**Dumitru Gafincu** — [github.com/dmtr-g](https://github.com/dmtr-g) — 115009621+dmtr-g@users.noreply.github.com

---

*Built as coursework for Introduction to Databases, Arden University. Grade: First Class.*
