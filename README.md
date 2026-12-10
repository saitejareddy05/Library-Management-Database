# Library Management Database — MySQL project

A complete relational database for a small library, built from scratch in **MySQL 8.0** and tested end to end
(every query in this project was executed on a real MySQL 8.0 server and the screenshots in `images/` show the real output).

| | |
|---|---|
| Database name | `library_db` |
| Tables | `authors`, `books`, `members`, `loans` |
| Naming style | `snake_case` everywhere (tables are plural, columns are `table_singular_id`, e.g. `author_id`) |
| Tool | MySQL Workbench (any 8.x version) |

---

## 1. Folder contents

```
library_db_project/
├── README.md                          <- this file
├── sql/
│   ├── 00_library_db_full_export.sql  <- DELIVERABLE: full schema + sample data (run this first)
│   ├── 01_part1_constraint_tests.sql  <- wrong data type, NULL, PK and FK experiments
│   ├── 02_queries_parts2_to_6.sql     <- every query for Parts 2-7 (SELECT ... DELETE)
│   └── 03_part7_dcl_demo.sql          <- GRANT / REVOKE demo (DCL)
└── images/                            <- ER diagram, JOIN diagram, and one result image per query
```

## 2. How to run it in MySQL Workbench

![How to run](images/how_to_run_in_workbench.png)

1. Open Workbench and connect to your local server.
2. **File → Open SQL Script…** → `sql/00_library_db_full_export.sql` → click the **lightning bolt** (Ctrl+Shift+Enter).
   This drops/recreates `library_db`, creates the 4 tables and loads the sample data (9 authors, 23 books, 10 members, 20 loans).
3. Click the refresh icon in the **SCHEMAS** panel — `library_db` appears.
4. Open the other scripts. Each experiment starts with a marker like `-- ##Q 2.3 | ...`.
   **Select one block and press Ctrl+Shift+Enter** (Execute Selection) so you see each result or error on its own.
5. Want to reset everything? Just run `00_library_db_full_export.sql` again.

Notes that save you trouble:
* **Safe Updates mode** (Workbench default) blocks `UPDATE`/`DELETE` without a key. All of mine filter on the primary key, so they work as-is.
* **`FULL OUTER JOIN` does not exist in MySQL.** It is emulated with `LEFT JOIN … UNION … RIGHT JOIN` (Query 4.5). Query 4.4 shows the real error.
* **Table-name case sensitivity depends on your operating system** (see Query 2.6). The screenshot was taken on Linux; on Windows `SELECT * FROM BOOKS` normally works.
* **Part 7 DCL demo** needs an account that can create users (the default `root` connection is fine).

---

## 3. ER diagram (Part 1 and Part 8)

![ER diagram](images/er_diagram.png)

*Your own Workbench version:* **Database → Reverse Engineer… (Ctrl+R)** → pick `library_db` → Next until the diagram opens →
**File → Export → Export as PNG**. It's good to include that real screenshot as well.

| Table | Primary key | Foreign keys | NOT NULL | NULL allowed |
|---|---|---|---|---|
| `authors` | `author_id` | – | `author_name` | `country` |
| `books` | `book_id` | `author_id → authors` | `title`, `genre`, `publication_year`, `total_copies` | – |
| `members` | `member_id` | – | `member_name`, `email` (also UNIQUE), `join_date` | `city` |
| `loans` | `loan_id` | `book_id → books`, `member_id → members` | `loan_date`, `due_date` | **`return_date`** (NULL until returned) |

---

## 4. List of queries written (with screenshots)

### Part 1 — Database fundamentals (`sql/01_part1_constraint_tests.sql`)
| # | What it proves | Image |
|---|---|---|
| 1.1 | **Wrong data type on purpose**: `TINYINT` cannot hold 2017 → *Error 1264 out of range* | `images/q1_01_wrong_data_type_on_purpose.png` |
| 1.2 | Fix with `ALTER TABLE … MODIFY` to `SMALLINT` → insert works | `images/q1_02_fix_the_data_type_and.png` |
| 1.3 | A `DATE` column rejects `'2026-13-45'` → *Error 1292* | `images/q1_03_a_date_column_also_rejects.png` |
| 1.5 | `NOT NULL` column rejects NULL → *Error 1048* | `images/q1_05_not_null_column_rejects_null.png` |
| 1.6 | `return_date` accepts NULL | `images/q1_06_null_column_accepts_null.png` |
| 1.7 | `loan_date` rejects NULL | `images/q1_07_not_null_on_loan_date.png` |
| 1.8 | Primary key rejects a duplicate → *Error 1062* | `images/q1_08_primary_key_rejects_a_duplicate.png` |
| 1.9 / 1.10 | **Foreign key** rejects a loan for a missing book / member → *Error 1452* | `images/q1_09_…png`, `images/q1_10_…png` |

### Part 2 — Writing SQL queries (`sql/02_queries_parts2_to_6.sql`)
| # | Query | Image |
|---|---|---|
| 2.1 | `SELECT *` all books | `q2_01_basic_select.png` |
| 2.2 | `WHERE publication_year > 2015` | `q2_02_where_with_a_simple_condition.png` |
| 2.3 | `(Fiction AND > 2015) OR author = 'Agatha Christie'` | `q2_03_complex_where_with_and_or.png` |
| 2.4 | `BETWEEN` years and `IN` list of cities | `q2_04_between_and_in.png` |
| 2.5 – 2.7 | **Case-sensitivity tests** (keywords, table names, text values, `BINARY`) | `q2_05…`, `q2_06…`, `q2_07…` |
| 2.8 | `LIKE 'The %'` | `q2_08_like_pattern_matching.png` |
| 2.9 / 2.10 | `IS NULL` finds unreturned loans; `= NULL` finds nothing (classic mistake) | `q2_09…`, `q2_10…` |

**Case sensitivity — what I found:** SQL *keywords* (`sElEcT`, `FrOm`) are never case sensitive; *column* names and *text values*
(`genre = 'FICTION'`) are not case sensitive with the default collation (use `BINARY` to force it); *table names* depend on the OS
(`lower_case_table_names`: 0 on Linux = case sensitive, 1 on Windows, 2 on macOS).

### Part 3 — Ordering, grouping, aggregates
| # | Query | Image |
|---|---|---|
| 3.1 / 3.2 | `ORDER BY` ascending / descending | `q3_01…`, `q3_02…` |
| 3.3 | `COUNT`, `SUM`, `AVG`, `MAX`, `MIN` (incl. average loan duration = 12.4 days) | `q3_03_aggregate_functions_count_sum_avg.png` |
| 3.4 | `GROUP BY` — books per author | `q3_04_group_by.png` |
| 3.5 | `GROUP BY … HAVING COUNT(*) > 3` → Jane Austen, Agatha Christie | `q3_05_group_by_having.png` |
| 3.6 | `DISTINCT` cities | `q3_06_distinct.png` |

### Part 4 — Joins
| # | Query | Image |
|---|---|---|
| 4.1 | `INNER JOIN` loans + books + members (aliases `l`, `b`, `m`) | `q4_01_inner_join_of_loans_books.png` |
| 4.2 | `LEFT JOIN` authors → books | `q4_02_left_join_every_author_even.png` |
| 4.3 | `RIGHT JOIN` authors → books | `q4_03_right_join_every_book_even.png` |
| 4.4 | `FULL OUTER JOIN` → **syntax error in MySQL** | `q4_04_full_outer_join.png` |
| 4.5 | FULL OUTER emulated with `LEFT JOIN UNION RIGHT JOIN` | `q4_05_full_outer_join_emulated_with.png` |
| 4.6 | Row counts of all join types side by side | `q4_06_compare_the_row_counts_of.png` |
| 4.7 | `NATURAL JOIN` vs `INNER JOIN … ON` | `q4_07_natural_join_vs_explicit_inner.png` |
| 4.8 | Four-table join with short aliases | `q4_08_four_table_join_with_short.png` |

**JOIN types side by side (3 sentences):**
An `INNER JOIN` keeps only rows that match on both sides (23 rows), so author Ruskin Bond, who has no books, disappears.
A `LEFT JOIN` keeps every author and fills the missing book columns with `NULL` (24 rows), while a `RIGHT JOIN` keeps every book (23 rows —
identical to the inner join here because every book must have an author thanks to the foreign key).
A `FULL OUTER JOIN` keeps unmatched rows from both sides (24 rows); MySQL has no such keyword, so it is built with `LEFT JOIN … UNION … RIGHT JOIN`.
`NATURAL JOIN` gives the same rows as `INNER JOIN … ON` but joins automatically on same-named columns and shows the shared column only once — convenient, but risky if someone later adds another column with a matching name.

![JOIN comparison](images/join_types_compared.png)

### Part 5 — Subqueries and sets
| # | Query | Image |
|---|---|---|
| 5.1 | Subquery in `WHERE`: members who borrowed more than the average (2.22) → Ravi, Anjali, Mohammed, Karthik | `q5_01_subquery_in_where.png` |
| 5.2 | `NOT IN` subquery: 7 books never borrowed | `q5_02_subquery_with_not_in.png` |
| 5.3 | Report with column aliases (`AS`) | `q5_03_column_aliases_in_a_report.png` |
| 5.4 | `UNION`: Members + Authors as "People" | `q5_04_union.png` |
| 5.5 | `UNION` (11 rows) vs `UNION ALL` (19 rows) | `q5_05_union_removes_duplicates_union_all.png` |

### Part 6 — INSERT / UPDATE / DELETE
| # | Statement | Image |
|---|---|---|
| 6.1 | `INSERT` a new author, book, member and loan | `q6_01_insert_new_rows_into_every.png` |
| 6.2 | `UPDATE` sets `return_date` | `q6_02_update.png` |
| 6.3 | `DELETE` a cancelled loan | `q6_03_delete.png` |
| 6.4 / 6.5 | `DELETE` a referenced book / member → **blocked by foreign key (Error 1451)** | `q6_04…`, `q6_05…` |
| 6.6 | Unreferenced rows can be deleted (child → parent order); data is back to the original | `q6_06…` |

---

## 5. Part 7 — Classification of SQL statements (DDL / DML / DCL)

![Classification](images/dml_ddl_dcl_classification.png)

| Statement | Category |
|---|---|
| `CREATE DATABASE`, `CREATE TABLE`, `ALTER TABLE … MODIFY`, `DROP TABLE`, `DROP DATABASE` | **DDL** |
| `INSERT`, `UPDATE`, `DELETE` | **DML** |
| `SELECT` (with `WHERE`, `JOIN`, `GROUP BY`, subqueries, `UNION`) | **DML** (query part, sometimes called DQL) |
| `CREATE USER`, `GRANT`, `REVOKE`, `DROP USER` | **DCL** (`images/q7_02_dcl.png`) |

## 6. Part 7 — Generative-AI query (Query 7.1, `images/q7_01_ai_generated_query_top_5.png`)

**Tool used:** Claude. **Prompt:** *"Using my library_db schema (authors, books, members, loans), write a query listing the 5 most borrowed books with author name, times borrowed and copies currently out."*

**What I verified:** it runs without errors on MySQL 8.0, the joins follow the real foreign keys, and the numbers match my manual count
(e.g. *Animal Farm*: 2 loans, 1 still out).

**What to double-check in any AI-written SQL (I checked each of these):**
* ✅ Correct: `LEFT JOIN loans` plus `COUNT(l.loan_id)` — not `COUNT(*)`, which would count a book with no loans as 1.
* ✅ Correct: every non-aggregated column (`b.title`, `a.author_name`) is listed in `GROUP BY`. MySQL would also accept a shorter `GROUP BY b.book_id` (it detects the dependency), but the explicit version also works in other databases.
* ⚠️ Weak point: `ORDER BY times_borrowed DESC` alone gives an unstable order when books tie (four books tie at 2 loans), so I added `b.title` as a tie-breaker.
* ⚠️ Weak point: "currently out" is computed as `SUM(return_date IS NULL)`; that relies on MySQL treating a comparison as 0/1 and would not work unchanged in other databases.

> **For your submission:** replace section 6 with *your own* experience if you ran a different prompt/tool — teachers like to see your own observations.

---

## 7. Self-check against the project list

* Part 1 ✔ schema, data types (wrong one tried and fixed), NULL / NOT NULL, primary keys, foreign keys (rejection proven), consistent snake_case
* Part 2 ✔ SELECT, WHERE, AND/OR, BETWEEN, IN, case-sensitivity tests, LIKE, IS NULL
* Part 3 ✔ ORDER BY, 5 aggregates, GROUP BY, HAVING, DISTINCT
* Part 4 ✔ INNER, LEFT, RIGHT, FULL (emulated), NATURAL, aliases
* Part 5 ✔ WHERE subquery, AS aliases, UNION vs UNION ALL
* Part 6 ✔ INSERT into every table, UPDATE, DELETE, FK behaviour on delete
* Part 7 ✔ DDL/DML/DCL table, GenAI query
* Part 8 ✔ `00_library_db_full_export.sql`, this README with ER diagram, query list and JOIN comparison
