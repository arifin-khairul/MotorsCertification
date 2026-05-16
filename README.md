# MotorsCertification — Microsoft SQL Server Certification Project

**Edureka Data Science & Machine Learning Program — Microsoft SQL Server Certification Project II**

A complete end-to-end Microsoft SQL Server project covering database design, data engineering, programmatic objects, security, backup, and cloud migration. The database was developed locally using **VS Code with the mssql extension** and subsequently migrated to **Azure SQL Database**.

---

## Scenario

**HerculesMotoCorp** is one of the most prominent retailers and garage handlers in the United States. They deal with all kinds of automobiles as well as custom-made vehicles ranging from bikes to cars. This makes their database extremely important — not only for record keeping, but to demonstrate to government authorities that their operations are well within the bounds of federal law.

**Problem Statement:** HerculesMotoCorp engaged an external company to build a comprehensive database that eases the work of their employees and provides shareholders with clear, accessible data. As the Database Administrator, the task was to design and implement that database end-to-end.

---

## Database Schema

The `MotorsCertification` database contains **8 tables** structured around a fully normalised relational model:

| Table | Description |
|---|---|
| `offices` | Branch office locations across 7 countries |
| `employees` | 23 staff records with a self-referencing reporting hierarchy |
| `customers` | Customer accounts linked to a sales representative |
| `orders` | Customer orders with date tracking and status |
| `orderdetails` | Line items per order (composite primary key) |
| `productlines` | Product category definitions (7 lines) |
| `products` | Scale model inventory with vendor and pricing data |
| `payments` | Customer payment records with cheque references |

**Relationship chain:** `offices` → `employees` → `customers` → `orders` → `orderdetails` ← `products` ← `productlines`; `customers` ← `payments`

All tables include appropriate **primary keys**, **foreign key constraints**, and **non-clustered indexes** on foreign key columns to support join performance.

---

## Tasks Completed

| # | Task | Key SQL / Concepts |
|---|---|---|
| 1 | Database & schema design — ER model with all 8 tables | `CREATE DATABASE`, `CREATE TABLE`, PKs, FKs, indexes |
| 2 | Populate all tables with the full classic-models dataset | `INSERT INTO` across all 8 tables |
| 3 | Inline comments before every task + ER diagram screenshot | Code documentation |
| 4 | Drop the two NULL-only columns from `productlines` | `ALTER TABLE … DROP COLUMN` |
| 5 | Verify all insertions with `SELECT` statements | `SELECT *` across all 8 tables |
| 6 | Find the highest and lowest payment amounts | `MAX()`, `MIN()` |
| 7 | Count of unique customer names | `COUNT(DISTINCT customerName)` |
| 8 | Create view `cust_payment` (customerName, amount, contactLastName, contactFirstName) from customers ∩ payments; select from it; truncate source; drop view | `CREATE VIEW`, `INNER JOIN`, `DROP VIEW` |
| 9 | Stored procedure `sp_GetClassicCars` — returns all Classic Cars products | `CREATE PROCEDURE`, `EXEC` |
| 10 | Inline table-valued function `fn_GetLowCreditCustomers` — customers with creditLimit < 96,800 | `CREATE FUNCTION … RETURNS TABLE` |
| 11 | Trigger `trg_employee_insert` — logs employeeNumber, lastName, firstName, officeCode to `employee_audit` on INSERT | `AFTER INSERT` trigger, audit table |
| 12 | Trigger `trg_payments_high_amount` — prints an alert when a payment amount exceeds $10,000 | `AFTER INSERT` trigger, conditional `PRINT` |
| 13 | Three-tier RBAC: Admin (full db_owner), HR (DML on employees + offices), Employee (SELECT on all tables) | `CREATE LOGIN`, `CREATE USER`, `CREATE ROLE`, `GRANT` |
| 14 | Database backup executed via `BACKUP DATABASE … TO DISK` in VS Code mssql extension — 730 pages, 0.197 s | `BACKUP DATABASE`, T-SQL backup |
| 15 | Activity Monitor observations: active sessions, wait types (ASYNC_NETWORK_IO, PAGEIOLATCH_SH), expensive full-table scans | SSMS Activity Monitor |
| 16 | Migrated workload to **Azure SQL Database** (Standard S0, Southeast Asia) — script executed against `herculesmotocorp-server.database.windows.net` via VS Code | Azure SQL Database, mssql extension |

---

## Screenshots

All screenshots are in the [`screenshots/`](./screenshots/) folder.

| File | What it shows |
|---|---|
| `Task_14_Backup Job + .bak file.jpg` | VS Code mssql extension running `BACKUP DATABASE MotorsCertification TO DISK` — 730 pages processed successfully in 0.197 s at 28.93 MB/s |
| `Task_16 Script Completed Successfully.jpg` | VS Code connected to `herculesmotocorp-server.database.windows.net` (Azure SQL Server) with the full T-SQL script executing and all tasks completing |
| `Task_16 VSCode Connected to Azure.jpg` | VS Code mssql extension connected to the Azure SQL instance, showing `MotorsCertification` in the Databases tree |
| `Task_16_Azure Portal Showing Database.jpg` | Azure Portal — `MotorsCertification` SQL Database on `herculesmotocorp-server`, resource group `HerculesMotoCorp-RG`, Southeast Asia, Standard S0 (10 DTUs), status **Online** |

---

## Tech Stack

| Tool | Purpose |
|---|---|
| Microsoft SQL Server | Database engine (local development) |
| VS Code + mssql extension | Query editor, backup execution, Azure connection |
| Azure SQL Database | Cloud-hosted production target (Standard S0) |
| T-SQL | Query language throughout |

---

## How to Run

### Option A — Restore the backup
1. Open SSMS or VS Code (mssql extension) and connect to your SQL Server instance.
2. Run:
   ```sql
   RESTORE DATABASE MotorsCertification
   FROM DISK = '<path_to_repo>\backup\MotorsCertification.bak'
   WITH REPLACE;
   ```

### Option B — Execute the script from scratch
1. Open `sql/MotorsCertification.sql` in SSMS or VS Code.
2. Run the script (F5 in SSMS / ▶ in VS Code).  
   The script will drop and recreate `MotorsCertification`, build all tables, insert all data, and execute Tasks 3–13 in sequence.

> **Requirement:** SQL Server 2016+ or Azure SQL Database (script uses standard T-SQL only).

---

## Project Structure

```
MotorsCertification/
├── sql/
│   └── MotorsCertification.sql          # Full T-SQL script — Tasks 1–13, notes for 14–16
├── backup/
│   └── MotorsCertification.bak          # Native SQL Server database backup (5.1 MB)
├── screenshots/
│   ├── Task_14_Backup Job + .bak file.jpg
│   ├── Task_16 Script Completed Successfully.jpg
│   ├── Task_16 VSCode Connected to Azure.jpg
│   └── Task_16_Azure Portal Showing Database.jpg
├── docs/
│   └── Edureka_SQL_Server_Certification_Project_II.pdf   # Original project brief
└── README.md
```

---

## Key Highlights

- **Self-referencing hierarchy:** The `employees` table references itself via `reportsTo`, correctly seeded with the President record inserted first.
- **Audit trail:** `trg_employee_insert` writes a timestamped row to `employee_audit` on every new employee insertion — a production-grade pattern for compliance logging.
- **Least-privilege RBAC:** Three roles with strictly scoped permissions — Admin inherits `db_owner`, HR has DML on two tables only, Employee has read-only access across all tables.
- **Cloud migration:** The entire workload was deployed to Azure SQL Database (PaaS) using VS Code's mssql extension, demonstrating cross-environment SQL Server tooling.
- **Inline table-valued function:** `fn_GetLowCreditCustomers()` is callable like a table in any `FROM` clause, making it a reusable, composable query unit.

---

## Author

**Khairul Arifin**  
Edureka Data Science & Machine Learning Program — Microsoft SQL Server Certification Project II
