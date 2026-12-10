-- =====================================================================
--  LIBRARY MANAGEMENT DATABASE  -  FULL EXPORT (schema + sample data)
--  Target : MySQL 8.0 (tested with MySQL Workbench)
--  Style  : snake_case for every table and column
--  Run    : File > Open SQL Script > Execute all (lightning bolt icon)
--  WARNING: drops and recreates the database `library_db`.
-- =====================================================================

DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db CHARACTER SET utf8mb4;
USE library_db;

-- ---------------------------------------------------------------------
--  DDL : TABLES
-- ---------------------------------------------------------------------
CREATE TABLE authors (
    author_id    INT          NOT NULL AUTO_INCREMENT,
    author_name  VARCHAR(100) NOT NULL,
    country      VARCHAR(50)  NULL,                 -- optional: may be unknown
    PRIMARY KEY (author_id)
);

CREATE TABLE books (
    book_id           INT          NOT NULL AUTO_INCREMENT,
    title             VARCHAR(200) NOT NULL,
    author_id         INT          NOT NULL,
    genre             VARCHAR(30)  NOT NULL,
    publication_year  SMALLINT     NOT NULL,
    total_copies      INT          NOT NULL DEFAULT 1,
    PRIMARY KEY (book_id),
    CONSTRAINT fk_books_authors
        FOREIGN KEY (author_id) REFERENCES authors (author_id)
);

CREATE TABLE members (
    member_id    INT          NOT NULL AUTO_INCREMENT,
    member_name  VARCHAR(100) NOT NULL,             -- NOT NULL: every member has a name
    email        VARCHAR(120) NOT NULL,
    city         VARCHAR(50)  NULL,
    join_date    DATE         NOT NULL,
    PRIMARY KEY (member_id),
    UNIQUE KEY uq_members_email (email)
);

CREATE TABLE loans (
    loan_id      INT   NOT NULL AUTO_INCREMENT,
    book_id      INT   NOT NULL,
    member_id    INT   NOT NULL,
    loan_date    DATE  NOT NULL,
    due_date     DATE  NOT NULL,
    return_date  DATE  NULL,                        -- NULL until the book is returned
    PRIMARY KEY (loan_id),
    CONSTRAINT fk_loans_books   FOREIGN KEY (book_id)   REFERENCES books (book_id),
    CONSTRAINT fk_loans_members FOREIGN KEY (member_id) REFERENCES members (member_id)
);

-- ---------------------------------------------------------------------
--  DML : SAMPLE DATA
-- ---------------------------------------------------------------------
INSERT INTO authors (author_id, author_name, country) VALUES
(1, 'Chinua Achebe',      'Nigeria'),
(2, 'Jane Austen',        'United Kingdom'),
(3, 'George Orwell',      'United Kingdom'),
(4, 'Haruki Murakami',    'Japan'),
(5, 'R.K. Narayan',       'India'),
(6, 'Agatha Christie',    'United Kingdom'),
(7, 'Yuval Noah Harari',  'Israel'),
(8, 'Arundhati Roy',      'India'),
(9, 'Ruskin Bond',        'India');                 -- has NO books (used for JOIN demos)

INSERT INTO books (book_id, title, author_id, genre, publication_year, total_copies) VALUES
( 1, 'Things Fall Apart',                1, 'Fiction',     1958, 3),
( 2, 'Arrow of God',                     1, 'Fiction',     1964, 1),
( 3, 'Pride and Prejudice',              2, 'Romance',     1813, 3),
( 4, 'Emma',                             2, 'Romance',     1815, 2),
( 5, 'Sense and Sensibility',            2, 'Romance',     1811, 2),
( 6, 'Mansfield Park',                   2, 'Romance',     1814, 1),
( 7, 'Animal Farm',                      3, 'Fiction',     1945, 4),
( 8, 'Nineteen Eighty-Four',             3, 'Fiction',     1949, 4),
( 9, 'The Road to Wigan Pier',           3, 'Non-Fiction', 1937, 1),
(10, 'Killing Commendatore',             4, 'Fiction',     2017, 2),
(11, 'First Person Singular',            4, 'Fiction',     2020, 2),
(12, 'The City and Its Uncertain Walls', 4, 'Fiction',     2023, 2),
(13, 'Malgudi Days',                     5, 'Fiction',     1943, 2),
(14, 'The Guide',                        5, 'Fiction',     1958, 3),
(15, 'Swami and Friends',                5, 'Fiction',     1935, 1),
(16, 'The Murder of Roger Ackroyd',      6, 'Mystery',     1926, 3),
(17, 'Murder on the Orient Express',     6, 'Mystery',     1934, 3),
(18, 'And Then There Were None',         6, 'Mystery',     1939, 2),
(19, 'The A.B.C. Murders',               6, 'Mystery',     1936, 2),
(20, 'Sapiens',                          7, 'Non-Fiction', 2011, 4),
(21, '21 Lessons for the 21st Century',  7, 'Non-Fiction', 2018, 2),
(22, 'Nexus',                            7, 'Non-Fiction', 2024, 2),
(23, 'The Ministry of Utmost Happiness', 8, 'Fiction',     2017, 2);

INSERT INTO members (member_id, member_name, email, city, join_date) VALUES
( 1, 'Ravi Kumar',      'ravi.kumar@example.com',      'Hyderabad',  '2023-01-15'),
( 2, 'Anjali Reddy',    'anjali.reddy@example.com',    'Hyderabad',  '2023-03-02'),
( 3, 'Suresh Babu',     'suresh.babu@example.com',     'Warangal',   '2023-06-20'),
( 4, 'Priya Sharma',    'priya.sharma@example.com',    'Bengaluru',  '2024-01-08'),
( 5, 'Mohammed Irfan',  'mohammed.irfan@example.com',  'Hyderabad',  '2024-02-14'),
( 6, 'Lakshmi Devi',    'lakshmi.devi@example.com',    'Vijayawada', '2024-05-30'),
( 7, 'Karthik Rao',     'karthik.rao@example.com',     'Bengaluru',  '2024-08-11'),
( 8, 'Sneha Patel',     'sneha.patel@example.com',     'Chennai',    '2025-01-19'),
( 9, 'Arjun Singh',     'arjun.singh@example.com',     'Delhi',      '2025-04-05'),
(10, 'Divya Nair',      'divya.nair@example.com',      'Chennai',    '2025-09-12');   -- has NO loans

INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date) VALUES
( 1,  7, 1, '2026-09-01', '2026-09-15', '2026-09-12'),
( 2,  8, 1, '2026-09-01', '2026-09-15', '2026-09-14'),
( 3, 16, 2, '2026-09-05', '2026-09-19', '2026-09-20'),   -- returned late
( 4, 17, 2, '2026-09-10', '2026-09-24', '2026-09-22'),
( 5,  3, 3, '2026-09-12', '2026-09-26', '2026-09-25'),
( 6, 21, 4, '2026-09-15', '2026-09-29', '2026-10-01'),   -- returned late
( 7, 10, 4, '2026-10-01', '2026-10-15', '2026-10-10'),
( 8, 14, 5, '2026-10-03', '2026-10-17', '2026-10-16'),
( 9,  1, 5, '2026-10-05', '2026-10-19', NULL),           -- still out
(10, 20, 6, '2026-10-08', '2026-10-22', '2026-10-20'),
(11,  7, 7, '2026-10-10', '2026-10-24', NULL),           -- still out
(12, 18, 7, '2026-10-12', '2026-10-26', NULL),           -- still out
(13, 19, 7, '2026-10-12', '2026-10-26', '2026-10-25'),
(14, 12, 8, '2026-11-01', '2026-11-15', NULL),           -- still out
(15, 22, 9, '2026-11-03', '2026-11-17', NULL),           -- still out
(16, 16, 1, '2026-11-05', '2026-11-19', '2026-11-15'),
(17,  4, 3, '2026-11-07', '2026-11-21', NULL),           -- still out
(18, 13, 2, '2026-11-10', '2026-11-24', NULL),           -- still out
(19,  8, 6, '2026-11-12', '2026-11-26', NULL),           -- still out
(20, 21, 5, '2026-11-15', '2026-11-29', '2026-11-27');

-- Quick sanity check
SELECT 'authors' AS table_name, COUNT(*) AS row_count FROM authors
UNION ALL SELECT 'books',   COUNT(*) FROM books
UNION ALL SELECT 'members', COUNT(*) FROM members
UNION ALL SELECT 'loans',   COUNT(*) FROM loans;
