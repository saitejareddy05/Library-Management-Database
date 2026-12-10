-- =====================================================================
--  PART 1 - DATABASE FUNDAMENTALS : constraint & data-type experiments
--  Run AFTER 00_library_db_full_export.sql
--  In MySQL Workbench: select ONE block at a time and press Ctrl+Shift+Enter
--  ("Execute selection") so you can see each error separately.
--  Blocks build on each other (1.1 creates type_demo, 1.2 fixes it, 1.4 drops it),
--  so run them in order. Errors in blocks marked "this FAILS" are EXPECTED.
--  Lines starting with "-- ##Q" are just markers, MySQL ignores them.
-- =====================================================================
USE library_db;

-- ##Q 1.1 | Wrong data type on purpose (TINYINT cannot hold a year) - this FAILS
CREATE TABLE type_demo (
    demo_id           INT PRIMARY KEY,
    publication_year  TINYINT,      -- WRONG type: TINYINT only holds -128..127
    loan_date         DATE
);
INSERT INTO type_demo VALUES (1, 2017, '2026-09-01');

-- ##Q 1.2 | Fix the data type (TINYINT -> SMALLINT) and insert again - this WORKS
ALTER TABLE type_demo MODIFY publication_year SMALLINT;
INSERT INTO type_demo VALUES (1, 2017, '2026-09-01');
SELECT * FROM type_demo;

-- ##Q 1.3 | A DATE column also rejects an impossible date - this FAILS
INSERT INTO type_demo VALUES (2, 2018, '2026-13-45');

-- ##Q 1.4 | Clean up the demo table
DROP TABLE type_demo;

-- ##Q 1.5 | NOT NULL column (member_name) rejects NULL - this FAILS
INSERT INTO members (member_id, member_name, email, city, join_date)
VALUES (901, NULL, 'no.name@example.com', 'Hyderabad', '2026-12-01');

-- ##Q 1.6 | NULL column (return_date) accepts NULL - this WORKS
INSERT INTO members (member_id, member_name, email, city, join_date)
VALUES (901, 'Test Member', 'test.member@example.com', NULL, '2026-12-01');
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (901, 2, 901, '2026-12-01', '2026-12-15', NULL);
SELECT loan_id, loan_date, due_date, return_date FROM loans WHERE loan_id = 901;

-- ##Q 1.7 | NOT NULL on loan_date rejects NULL - this FAILS
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (902, 2, 901, NULL, '2026-12-15', NULL);

-- ##Q 1.8 | Primary key rejects a duplicate id - this FAILS
INSERT INTO authors (author_id, author_name, country) VALUES (1, 'Duplicate Author', 'India');

-- ##Q 1.9 | Foreign key rejects a loan for a book that does not exist - this FAILS
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (903, 9999, 1, '2026-12-01', '2026-12-15', NULL);

-- ##Q 1.10 | Foreign key rejects a loan for a member that does not exist - this FAILS
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (904, 1, 9999, '2026-12-01', '2026-12-15', NULL);

-- ##Q 1.11 | Clean up the test rows so the data matches the export again
DELETE FROM loans   WHERE loan_id = 901;
DELETE FROM members WHERE member_id = 901;
SELECT (SELECT COUNT(*) FROM loans) AS loans_now, (SELECT COUNT(*) FROM members) AS members_now;
