# README — Part 1: Relational Database Design and SQL Querying

---

## Normalization Walkthrough (Task 1.1)

### Original Table
`StudentRecords(student_id, student_name, department, advisor_name, advisor_email, course_code, course_name, instructor_name, instructor_email, enrollment_year, marks_obtained)`

Composite key: `(student_id, course_code)`

### Functional Dependencies

| FD | Dependency | Type |
|---|---|---|
| FD1 | `student_id → student_name, department, advisor_name, advisor_email` | Partial dependency |
| FD2 | `advisor_name → advisor_email` | Transitive dependency (via FD1) |
| FD3 | `course_code → course_name, instructor_name, instructor_email` | Partial dependency |
| FD4 | `instructor_name → instructor_email` | Transitive dependency (via FD3) |
| FD5 | `(student_id, course_code) → enrollment_year, marks_obtained` | Full dependency on composite key |

### BCNF Decomposition

| Table | Primary Key | Foreign Keys | FD Resolved |
|---|---|---|---|
| `Instructors` | `instructor_name` | — | FD4 |
| `Courses` | `course_code` | `instructor_name → Instructors` | FD3 |
| `Advisors` | `advisor_name` | — | FD2 |
| `Students` | `student_id` | `advisor_name → Advisors` | FD1 |
| `Enrollments` | `(student_id, course_code)` | `student_id → Students`, `course_code → Courses` | FD5 |

### Data Integrity Analysis

| Integrity Type | Status | Reason |
|---|---|---|
| Entity Integrity | Satisfied | Every table has a PRIMARY KEY; NULL primary keys are rejected. |
| Referential Integrity | Satisfied | All foreign keys declared with REFERENCES; orphan rows are prevented. |
| Domain Integrity | Satisfied | INT for IDs, VARCHAR for names/emails, DECIMAL(5,2) for marks, DEFAULT on enrollment_year. |
| User-Defined Integrity | Partially satisfied | No CHECK constraint on marks_obtained range (0–100) or enrollment_year minimum — could be added. |

---

## Design Decisions for Data Types and Constraints

- `student_id INT` — numeric IDs are compact and efficient for indexing and joins.
- `marks_obtained DECIMAL(5,2)` — avoids floating-point rounding errors; supports values like 98.75.
- `advisor_name` and `instructor_name` used as natural primary keys to keep the schema simple per task scope; in production a surrogate INT key would be preferred.
- `enrollment_year DEFAULT 2025` — most enrollments are current-year; a constant default is acceptable per the task specification.

---

## Transaction Analysis (Task 1.5)

### 1.5b — Non-Repeatable Read
T1 reads marks, T2 updates and commits, T1 re-reads and sees a different value within the same transaction. Minimum isolation level to prevent it: **REPEATABLE READ**.

### 1.5c — Lost Update / Phantom Insert (Over-Enrollment)
Both T1 and T2 read enrollment count = 29 (capacity 30), both insert, result is 31 enrollments. Minimum isolation level to prevent it: **SERIALIZABLE** (or explicit `SELECT ... FOR UPDATE`).

### 1.5d — MVCC and Snapshot Isolation
Under MVCC, the reporting transaction reads from a snapshot taken at its start time. Even after the write transaction commits new marks, the reporting transaction sees the old value. The isolation level that guarantees this consistent snapshot is **REPEATABLE READ** (PostgreSQL implements this as Snapshot Isolation internally).

Trade-off: long-running read transactions hold references to old row versions, preventing VACUUM from reclaiming dead tuples in PostgreSQL, which causes table bloat over time in high-write workloads.
