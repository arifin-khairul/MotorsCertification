# MotorsCertification — Microsoft SQL Server Project

A complete Microsoft SQL Server (T-SQL) database project built as part of the **Edureka SQL Server Certification**. The project models a fictional motor vehicle collectibles company called **HerculesMotoCorp** and demonstrates a wide range of database engineering skills — from schema design and data manipulation to stored procedures, triggers, views, user-defined functions, and access control.

---

## Database Schema

The `MotorsCertification` database contains **8 tables** structured around a classic relational model:

| Table | Description |
|---|---|
| `offices` | Branch office locations worldwide |
| `employees` | Staff records with self-referencing hierarchy (reportsTo) |
| `customers` | Customer accounts linked to a sales rep |
| `orders` | Customer orders with status tracking |
| `orderdetails` | Line items per order (composite PK) |
| `productlines` | Product category definitions |
| `products` | Scale model inventory with pricing |
| `payments` | Customer payment records |

**ERD relationships:** `offices` → `employees` → `customers` → `orders` → `orderdetails` ← `products` ← `productlines`; `customers` ← `payments`

---

## Tasks Covered

| Task | Topic | Key Concepts |
|---|---|---|
| 1 | Database & Table Creation | `CREATE DATABASE`, `CREATE TABLE`, Primary Keys, Foreign Keys, Indexes |
| 2 | Data Population | `INSERT INTO` across all 8 tables (full classic-models dataset) |
| 3 | ER Diagram | Entity-Relationship diagram generated via SSMS |
| 4 | Schema Modification | `ALTER TABLE … DROP COLUMN` |
| 5 | Data Verification | `SELECT *` across all tables |
| 6 | Aggregate Functions | `MAX()`, `MIN()` on payment amounts |
| 7 | Distinct Count | `COUNT(DISTINCT …)` on customer names |
| 8 | Views | `CREATE VIEW`, `SELECT`, `DROP VIEW` |
| 9 | Stored Procedure | `CREATE PROCEDURE` — filter products by product line |
| 10 | User-Defined Function | `CREATE FUNCTION` — return customers below a credit limit |
| 11 | DML Trigger (Audit Log) | `AFTER INSERT` trigger on `employees` → writes to `employee_audit` |
| 12 | DML Trigger (Alert) | `AFTER INSERT` trigger on `payments` → alerts on high-value transactions |
| 13 | Security & Access Control | SQL Logins, Database Users, Roles, `GRANT` permissions |
| 14 | Backup Job Scheduling | SQL Server Agent job to automate full database backup |
| 15 | Activity Monitor | SSMS Activity Monitor — session analysis, wait types, expensive queries |
| 16 | Azure Migration | Migration strategy: Azure SQL Database (DMA + DMS) or SQL Server on Azure VM |

> **Note:** Tasks 14–16 require SSMS GUI or Azure Portal; the steps and observations are documented in comments within the SQL script.

---

## Tech Stack

- **Database Engine:** Microsoft SQL Server (T-SQL)
- **IDE:** SQL Server Management Studio (SSMS)
- **Backup:** `.bak` native SQL Server backup format

---

## How to Run

### Option A — Restore the Backup
1. Open SSMS and connect to your SQL Server instance.
2. Right-click **Databases** → **Restore Database…**
3. Select **Device** → browse to `backup/MotorsCertification.bak`.
4. Click **OK** to restore.

### Option B — Run the SQL Script from Scratch
1. Open SSMS and connect to your SQL Server instance.
2. Open `sql/MotorsCertification.sql`.
3. Execute the script (F5). It will:
   - Drop and recreate the `MotorsCertification` database.
   - Create all tables with constraints and indexes.
   - Populate all tables with sample data.
   - Run all task queries (Tasks 3–13).

> **Prerequisite:** SQL Server 2016 or later (script uses standard T-SQL; no version-specific features required).

---

## Project Structure

```
MotorsCertification/
├── sql/
│   └── MotorsCertification.sql   # Full T-SQL script (Tasks 1–13 + notes for 14–16)
├── backup/
│   └── MotorsCertification.bak   # Native SQL Server database backup
├── screenshots/
│   └── ...                        # SSMS screenshots (ER diagram, query results, etc.)
└── README.md
```

---

## Screenshots

See the [`screenshots/`](./screenshots/) folder for:
- Entity-Relationship (ER) Diagram
- Query result outputs (SELECT, aggregates, stored procedure, function, triggers)
- Activity Monitor observations (Task 15)

---

## Key Highlights

- **Relational integrity:** All foreign key constraints defined with appropriate dependency ordering; self-referencing employee hierarchy handled correctly.
- **Audit trigger:** `trg_employee_insert` writes a timestamped record to `employee_audit` on every `INSERT` into `employees`.
- **Payment alert trigger:** `trg_payments_high_amount` prints a real-time alert for any payment exceeding $10,000.
- **Role-based access control:** Three roles (`RoleAdmin`, `RoleHR`, `RoleEmployee`) with least-privilege permissions applied per business function.
- **Inline table-valued function:** `fn_GetLowCreditCustomers()` returns a filtered, reusable result set for low-credit customers.

---

## Author

**Khairul Arifin**  
Edureka SQL Server Certification Project
