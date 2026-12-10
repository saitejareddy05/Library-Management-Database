-- =====================================================================
--  PARTS 2-6 : QUERIES  (SELECT, filtering, grouping, joins, subqueries, DML)
--  Run AFTER 00_library_db_full_export.sql
--  Part 6 changes data and then cleans up after itself. If anything looks
--  different, just re-run 00_library_db_full_export.sql to reset.
--  MySQL Workbench tip: "Safe Updates" is ON by default, so every UPDATE/DELETE
--  below filters on the PRIMARY KEY (loan_id = ...), which Safe Updates allows.
-- =====================================================================
USE library_db;

-- ========================== PART 2 : WRITING SQL QUERIES ==========================

-- ##Q 2.1 | Basic SELECT - pull all books
SELECT * FROM books;

-- ##Q 2.2 | WHERE with a simple condition - books published after 2015
SELECT book_id, title, publication_year
FROM books
WHERE publication_year > 2015;

-- ##Q 2.3 | Complex WHERE with AND / OR / parentheses
-- (Fiction AND published after 2015)  OR  (written by Agatha Christie)
SELECT b.title, b.genre, b.publication_year, a.author_name
FROM books b
JOIN authors a ON a.author_id = b.author_id
WHERE (b.genre = 'Fiction' AND b.publication_year > 2015)
   OR a.author_name = 'Agatha Christie';

-- ##Q 2.4 | BETWEEN and IN
SELECT title, publication_year
FROM books
WHERE publication_year BETWEEN 1930 AND 1950
ORDER BY publication_year;
SELECT member_name, city
FROM members
WHERE city IN ('Hyderabad', 'Chennai', 'Delhi');

-- ##Q 2.5 | Case sensitivity (a) - keywords are NOT case sensitive
sElEcT Title, GENRE FrOm books WhErE publication_year > 2020;

-- ##Q 2.6 | Case sensitivity (b) - table names: depends on the operating system
-- Linux (this run): case-sensitive -> FAILS.  Windows/macOS Workbench: usually WORKS.
SELECT * FROM BOOKS;
SHOW VARIABLES LIKE 'lower_case_table_names';

-- ##Q 2.7 | Case sensitivity (c) - text VALUES: default collation ignores case
SELECT title, genre FROM books WHERE genre = 'FICTION' AND publication_year > 2020;
SELECT title, genre FROM books WHERE BINARY genre = 'FICTION';

-- ##Q 2.8 | LIKE pattern matching - titles starting with "The"
SELECT book_id, title
FROM books
WHERE title LIKE 'The %';

-- ##Q 2.9 | NULL handling - loans not yet returned (IS NULL)
SELECT loan_id, book_id, member_id, loan_date, due_date
FROM loans
WHERE return_date IS NULL;

-- ##Q 2.10 | Common mistake: "= NULL" never matches anything
SELECT loan_id FROM loans WHERE return_date = NULL;

-- ========================== PART 3 : ORDER BY, GROUP BY, AGGREGATES ==========================

-- ##Q 3.1 | ORDER BY ascending (oldest books first)
SELECT title, publication_year
FROM books
ORDER BY publication_year ASC, title ASC
LIMIT 8;

-- ##Q 3.2 | ORDER BY descending (newest members first)
SELECT member_name, city, join_date
FROM members
ORDER BY join_date DESC;

-- ##Q 3.3 | Aggregate functions: COUNT, SUM, AVG, MAX, MIN
SELECT COUNT(*)                        AS total_books,
       SUM(total_copies)               AS total_copies,
       MAX(publication_year)           AS newest_year,
       MIN(publication_year)           AS oldest_year,
       ROUND(AVG(publication_year), 1) AS avg_year
FROM books;
SELECT COUNT(*)                                     AS returned_loans,
       ROUND(AVG(DATEDIFF(return_date, loan_date)), 1) AS avg_loan_days,
       MAX(DATEDIFF(return_date, loan_date))        AS longest_loan_days,
       MIN(DATEDIFF(return_date, loan_date))        AS shortest_loan_days
FROM loans
WHERE return_date IS NOT NULL;

-- ##Q 3.4 | GROUP BY - number of books per author
SELECT a.author_name, COUNT(b.book_id) AS number_of_books
FROM authors a
LEFT JOIN books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.author_name
ORDER BY number_of_books DESC, a.author_name;

-- ##Q 3.5 | GROUP BY + HAVING - authors with MORE THAN 3 books
SELECT a.author_name, COUNT(*) AS number_of_books
FROM authors a
JOIN books b ON b.author_id = a.author_id
GROUP BY a.author_id, a.author_name
HAVING COUNT(*) > 3;

-- ##Q 3.6 | DISTINCT - unique cities members live in
SELECT DISTINCT city
FROM members
ORDER BY city;

-- ========================== PART 4 : JOINS ==========================

-- ##Q 4.1 | INNER JOIN of Loans + Books + Members (with table aliases l, b, m)
SELECT l.loan_id, m.member_name, b.title, l.loan_date, l.return_date
FROM loans   l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
ORDER BY l.loan_id;

-- ##Q 4.2 | LEFT JOIN (authors -> books): every author, even with no books
SELECT a.author_name, b.title
FROM authors a
LEFT JOIN books b ON b.author_id = a.author_id
ORDER BY b.book_id IS NOT NULL, a.author_name, b.title
LIMIT 6;

-- ##Q 4.3 | RIGHT JOIN (authors -> books): every book, even with no author
SELECT a.author_name, b.title
FROM authors a
RIGHT JOIN books b ON b.author_id = a.author_id
ORDER BY a.author_id IS NOT NULL, b.title
LIMIT 6;
SELECT COUNT(*) AS books_without_author
FROM authors a
RIGHT JOIN books b ON b.author_id = a.author_id
WHERE a.author_id IS NULL;

-- ##Q 4.4 | FULL OUTER JOIN - MySQL does NOT support the keyword (this FAILS)
SELECT a.author_name, b.title
FROM authors a
FULL OUTER JOIN books b ON b.author_id = a.author_id;

-- ##Q 4.5 | FULL OUTER JOIN emulated with LEFT JOIN UNION RIGHT JOIN
SELECT a.author_name, b.title
FROM authors a LEFT JOIN books b ON b.author_id = a.author_id
UNION
SELECT a.author_name, b.title
FROM authors a RIGHT JOIN books b ON b.author_id = a.author_id
ORDER BY title IS NOT NULL, author_name, title
LIMIT 6;

-- ##Q 4.6 | Compare the row counts of all four join types side by side
SELECT 'INNER JOIN' AS join_type, COUNT(*) AS rows_returned
FROM authors a INNER JOIN books b ON b.author_id = a.author_id
UNION ALL
SELECT 'LEFT JOIN', COUNT(*)
FROM authors a LEFT JOIN books b ON b.author_id = a.author_id
UNION ALL
SELECT 'RIGHT JOIN', COUNT(*)
FROM authors a RIGHT JOIN books b ON b.author_id = a.author_id
UNION ALL
SELECT 'FULL OUTER (emulated)', COUNT(*) FROM (
    SELECT a.author_id AS aid, b.book_id AS bid
    FROM authors a LEFT JOIN books b ON b.author_id = a.author_id
    UNION
    SELECT a.author_id, b.book_id
    FROM authors a RIGHT JOIN books b ON b.author_id = a.author_id
) AS full_join;

-- ##Q 4.7 | NATURAL JOIN vs explicit INNER JOIN ... ON (look at the columns!)
SELECT * FROM books NATURAL JOIN authors ORDER BY book_id LIMIT 3;
SELECT * FROM books b INNER JOIN authors a ON b.author_id = a.author_id ORDER BY b.book_id LIMIT 3;

-- ##Q 4.8 | Four-table join with short aliases for a readable report
SELECT m.member_name AS member, b.title AS book, a.author_name AS author, l.loan_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
JOIN authors a ON a.author_id = b.author_id
WHERE a.country = 'United Kingdom'
ORDER BY l.loan_date, m.member_name;

-- ========================== PART 5 : SUBQUERIES AND SETS ==========================

-- ##Q 5.1 | Subquery in WHERE - members who borrowed MORE books than the average borrower
SELECT member_id, member_name, city
FROM members
WHERE member_id IN (
    SELECT member_id
    FROM loans
    GROUP BY member_id
    HAVING COUNT(*) > (
        SELECT AVG(c) FROM (SELECT COUNT(*) AS c FROM loans GROUP BY member_id) AS per_member
    )
);
SELECT ROUND(AVG(c), 2) AS average_loans_per_borrower
FROM (SELECT COUNT(*) AS c FROM loans GROUP BY member_id) AS per_member;

-- ##Q 5.2 | Subquery with NOT IN - books that have never been borrowed
SELECT book_id, title
FROM books
WHERE book_id NOT IN (SELECT book_id FROM loans)
ORDER BY book_id;

-- ##Q 5.3 | Column aliases (AS) in a report-style query
SELECT m.member_name                      AS `Member`,
       b.title                            AS `Book Title`,
       a.author_name                      AS `Author`,
       DATE_FORMAT(l.loan_date, '%d-%b-%Y') AS `Borrowed On`,
       CASE WHEN l.return_date IS NULL THEN 'Not returned' ELSE 'Returned' END AS `Status`
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN books   b ON b.book_id   = l.book_id
JOIN authors a ON a.author_id = b.author_id
ORDER BY l.loan_date DESC, l.loan_id DESC
LIMIT 8;

-- ##Q 5.4 | UNION - Members and Authors combined as "People"
SELECT member_name AS person_name, 'Member' AS role FROM members
UNION
SELECT author_name, 'Author' FROM authors
ORDER BY person_name
LIMIT 10;

-- ##Q 5.5 | UNION removes duplicates, UNION ALL keeps them
SELECT country AS place FROM authors
UNION
SELECT city FROM members
ORDER BY place;
SELECT country AS place FROM authors
UNION ALL
SELECT city FROM members
ORDER BY place;
SELECT 'UNION' AS operator, COUNT(*) AS rows_returned
FROM (SELECT country AS place FROM authors UNION SELECT city FROM members) AS u
UNION ALL
SELECT 'UNION ALL', COUNT(*)
FROM (SELECT country AS place FROM authors UNION ALL SELECT city FROM members) AS u2;

-- ========================== PART 6 : INSERT, UPDATE, DELETE ==========================

-- ##Q 6.1 | INSERT new rows into every table
INSERT INTO authors (author_id, author_name, country)
VALUES (10, 'Rabindranath Tagore', 'India');
INSERT INTO books (book_id, title, author_id, genre, publication_year, total_copies)
VALUES (24, 'Gitanjali', 10, 'Poetry', 1910, 2);
INSERT INTO members (member_id, member_name, email, city, join_date)
VALUES (11, 'Meena Iyer', 'meena.iyer@example.com', 'Hyderabad', '2026-12-01');
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date)
VALUES (21, 24, 11, '2026-12-01', '2026-12-15', NULL);
SELECT l.loan_id, m.member_name, b.title, l.loan_date, l.return_date
FROM loans l JOIN members m ON m.member_id = l.member_id JOIN books b ON b.book_id = l.book_id
WHERE l.loan_id = 21;

-- ##Q 6.2 | UPDATE - mark the loan as returned
UPDATE loans SET return_date = '2026-12-08' WHERE loan_id = 21;
SELECT loan_id, loan_date, due_date, return_date FROM loans WHERE loan_id = 21;

-- ##Q 6.3 | DELETE - remove a cancelled loan
DELETE FROM loans WHERE loan_id = 21;
SELECT COUNT(*) AS loans_left FROM loans;

-- ##Q 6.4 | DELETE a row that other rows depend on - the foreign key BLOCKS it
DELETE FROM books WHERE book_id = 1;

-- ##Q 6.5 | Same protection for members who have loans
DELETE FROM members WHERE member_id = 1;

-- ##Q 6.6 | Rows nobody references CAN be deleted - clean up in child-to-parent order
DELETE FROM books   WHERE book_id   = 24;
DELETE FROM members WHERE member_id = 11;
DELETE FROM authors WHERE author_id = 10;
SELECT (SELECT COUNT(*) FROM authors) AS authors, (SELECT COUNT(*) FROM books) AS books,
       (SELECT COUNT(*) FROM members) AS members, (SELECT COUNT(*) FROM loans) AS loans;

-- ========================== PART 7 : GENERATIVE-AI QUERY ==========================

-- ##Q 7.1 | AI-generated query (Claude): top 5 most-borrowed books, with author and how many copies are out now
-- Prompt used: "Using my library_db schema (authors, books, members, loans), write a query
-- listing the 5 most borrowed books with author name, times borrowed and copies currently out."
SELECT b.title,
       a.author_name,
       COUNT(l.loan_id)                      AS times_borrowed,
       SUM(l.return_date IS NULL)            AS currently_out
FROM books b
JOIN authors a      ON a.author_id = b.author_id
LEFT JOIN loans l   ON l.book_id   = b.book_id
GROUP BY b.book_id, b.title, a.author_name
HAVING COUNT(l.loan_id) > 0
ORDER BY times_borrowed DESC, b.title
LIMIT 5;
