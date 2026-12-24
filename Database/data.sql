-- ============================================================
-- data.sql  --  BitsAndBooks Bookstore Database
-- ============================================================
-- This file rebuilds the entire database from scratch.
-- It covers two things:
--   PART 1: Load all book/author/publisher data from the CSV
--   PART 2: Insert sample customer, order, and review data
--
-- HOW TO RUN (from your terminal, in the project folder):
--
--   sqlite3 Database/database.sqlite ".read Schema/schema.sql"
--   sqlite3 Database/database.sqlite ".read Database/data.sql"
--
-- The CSV file "Proj Data Unix.csv" must be in the same folder.
-- ============================================================

PRAGMA foreign_keys = ON;

-- ============================================================
-- PART 1 - LOAD CSV DATA VIA STAGING TABLE
-- ============================================================

-- Create a flat staging table that mirrors the CSV columns.
-- We import the raw CSV into this table first, then use simple
-- SQL INSERT statements to populate the normalised tables.
DROP TABLE IF EXISTS staging_raw;

CREATE TABLE staging_raw (
    ISBN      TEXT,
    Title     TEXT,
    Authors   TEXT,
    Publisher TEXT,
    Year      TEXT,
    Price     TEXT,
    Category  TEXT
);

-- Import the CSV directly into staging_raw.
-- --skip 2 skips the "Books" title row and the column header row.
.mode csv
.import --skip 2 "Database/Proj Data Unix.csv" staging_raw

-- ------------------------------------------------------------
-- PUBLISHERS
-- Pull one row per distinct publisher from book rows only
-- (rows where ISBN is not empty).
-- ------------------------------------------------------------
INSERT OR IGNORE INTO Publisher (Company)
SELECT DISTINCT Publisher
FROM staging_raw
WHERE ISBN != '' AND Publisher != '';

-- ------------------------------------------------------------
-- PEOPLE  (author names from the CSV)
-- Each name is split on the first space:
--   first_name = everything before the first space
--   last_name  = everything from the first space onward
-- Example: "Terry Pratchett"  -> first="Terry", last="Pratchett"
-- Example: "Angela C. Buraglia" -> first="Angela", last="C. Buraglia"
-- Queries that filter on last_name (e.g. last_name = 'Pratchett')
-- still work correctly with this approach.
-- ------------------------------------------------------------
INSERT OR IGNORE INTO People (first_name, last_name)
SELECT DISTINCT
    SUBSTR(Authors, 1, INSTR(Authors || ' ', ' ') - 1),
    SUBSTR(Authors, INSTR(Authors || ' ', ' ') + 1)
FROM staging_raw
WHERE Authors != '';

-- ------------------------------------------------------------
-- AUTHORS
-- Every person loaded above came from the Authors column,
-- so they all belong in the Author role table.
-- ------------------------------------------------------------
INSERT OR IGNORE INTO Author (person_ID)
SELECT person_ID FROM People;

-- ------------------------------------------------------------
-- BOOKS
-- Only import rows that have a non-empty ISBN (book rows).
-- INSERT OR IGNORE silently skips the one duplicate ISBN in
-- the CSV (0743206061 appears twice).
-- REPLACE strips the leading $ from price values like "$34.99".
-- ------------------------------------------------------------
INSERT OR IGNORE INTO Book (ISBN, Title, Year, Category, Price, publisher_ID)
SELECT
    s.ISBN,
    s.Title,
    CAST(s.Year AS INTEGER),
    s.Category,
    CAST(REPLACE(s.Price, '$', '') AS REAL),
    p.publisher_ID
FROM staging_raw s
JOIN Publisher p ON p.Company = s.Publisher
WHERE s.ISBN != '';

-- ------------------------------------------------------------
-- STOCK  (default 10 copies per book)
-- ------------------------------------------------------------
INSERT OR IGNORE INTO Stock (ISBN, quantity)
SELECT ISBN, 10
FROM staging_raw
WHERE ISBN != '';

-- ------------------------------------------------------------
-- WRITES  (links each author to their book)
--
-- The CSV stores co-authors on continuation rows that have an
-- empty ISBN field. To connect each author row back to its book,
-- we use the rowid -- SQLite's built-in row number. For any
-- given author row, its book is the nearest row above it that
-- has a non-empty ISBN. The subquery finds that row.
--
-- Example in the CSV:
--   rowid 1: "0782140661", "OCP: ...", "Chip Dawes",  ...  <- book row
--   rowid 2: "",           "",         "Biju Thomas", ...  <- co-author row
--   rowid 3: "",           "",         "Doug Stuns",  ...  <- co-author row
--
-- For rowid 2 and 3, the subquery returns "0782140661" as the book ISBN.
-- ------------------------------------------------------------
INSERT OR IGNORE INTO Writes (author_ID, ISBN)
SELECT
    pe.person_ID,
    (SELECT s2.ISBN
     FROM   staging_raw s2
     WHERE  s2.rowid <= s1.rowid
       AND  s2.ISBN  != ''
     ORDER  BY s2.rowid DESC
     LIMIT  1)
FROM staging_raw s1
JOIN People pe
  ON  pe.first_name = SUBSTR(s1.Authors, 1, INSTR(s1.Authors || ' ', ' ') - 1)
  AND pe.last_name  = SUBSTR(s1.Authors, INSTR(s1.Authors || ' ', ' ') + 1)
WHERE s1.Authors != '';

-- Staging table is no longer needed.
DROP TABLE staging_raw;

-- ============================================================
-- PART 2 - SAMPLE DATA  (not in the CSV)
-- ============================================================

-- ------------------------------------------------------------
-- CUSTOMERS  (6 customers with realistic names, emails, phones, addresses)
-- ------------------------------------------------------------
INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Alice', 'Brown', 'alice@gmail.com', '614-555-0101');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '123 Main St, Columbus, OH 43201'
FROM People WHERE Email = 'alice@gmail.com';

INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Bob', 'Smith', 'bob@yahoo.com', '614-555-0102');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '456 Oak Ave, Columbus, OH 43202'
FROM People WHERE Email = 'bob@yahoo.com';

INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Charlie', 'Davis', 'charlie@hotmail.com', '614-555-0103');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '789 Pine Rd, Columbus, OH 43203'
FROM People WHERE Email = 'charlie@hotmail.com';

INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Diana', 'Lee', 'diana@outlook.com', '614-555-0104');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '321 Elm St, Columbus, OH 43204'
FROM People WHERE Email = 'diana@outlook.com';

INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Evan', 'Martinez', 'evan@gmail.com', '614-555-0105');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '654 Maple Dr, Columbus, OH 43205'
FROM People WHERE Email = 'evan@gmail.com';

INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Fiona', 'Chen', 'fiona@gmail.com', '614-555-0106');

INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '987 Birch Ln, Columbus, OH 43206'
FROM People WHERE Email = 'fiona@gmail.com';

-- ------------------------------------------------------------
-- STOCK ADJUSTMENTS  (simulate a few low-stock titles)
-- ------------------------------------------------------------
UPDATE Stock SET quantity = 5 WHERE ISBN = '0782140661';
UPDATE Stock SET quantity = 3 WHERE ISBN = '0471200247';
UPDATE Stock SET quantity = 2 WHERE ISBN = '0072227710';
UPDATE Stock SET quantity = 4 WHERE ISBN = '1558605525';

-- ------------------------------------------------------------
-- ORDERS  (10 orders across 6 customers with realistic statuses)
-- ------------------------------------------------------------
INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 1, '2024-10-01', 'Delivered',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'alice@gmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 2, '2024-10-05', 'Delivered',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'alice@gmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 3, '2024-10-03', 'Shipped',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'bob@yahoo.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 4, '2024-10-07', 'Delivered',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'charlie@hotmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 5, '2024-10-08', 'Pending',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'charlie@hotmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 6, '2024-10-10', 'Delivered',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'diana@outlook.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 7, '2024-10-12', 'Shipped',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'evan@gmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 8, '2024-10-14', 'Processing',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'evan@gmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 9, '2024-10-15', 'Delivered',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'fiona@gmail.com');

INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 10, '2024-10-18', 'Pending',
       (SELECT C.person_ID FROM Customer C JOIN People P ON P.person_ID = C.person_ID WHERE P.Email = 'bob@yahoo.com');

-- ------------------------------------------------------------
-- ORDER ITEMS
-- ISBN values are kept as text (VARCHAR) throughout to preserve
-- leading zeroes (e.g. '0782140661' not 782140661).
-- ------------------------------------------------------------
-- Order 1 (Alice)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (1, '0782140661', 1, 104.97);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (1, '0072227885', 1, 34.99);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (1, '0061092177', 1, 7.99);

-- Order 2 (Alice)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (2, '0471200247', 1, 50.00);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (2, '0060502935', 2, 7.99);

-- Order 3 (Bob)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (3, '1558605525', 2, 49.95);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (3, '0782140661', 1, 104.97);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (3, '0061020648', 1, 7.99);

-- Order 4 (Charlie)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (4, '0072227710', 1, 17.49);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (4, '0471200247', 1, 50.00);

-- Order 5 (Charlie)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (5, '0201615762', 3, 38.49);

-- Order 6 (Diana)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (6, '0060502935', 1, 7.99);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (6, '0072227885', 1, 34.99);

-- Order 7 (Evan)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (7, '0782140661', 1, 104.97);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (7, '1558605525', 1, 49.95);

-- Order 8 (Evan)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (8, '0061092177', 2, 7.99);

-- Order 9 (Fiona)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (9, '0471200247', 2, 50.00);
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (9, '0061020648', 1, 7.99);

-- Order 10 (Bob)
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (10, '0072227710', 1, 17.49);

-- ------------------------------------------------------------
-- REVIEWS  (8 reviews across different customers and books)
-- ------------------------------------------------------------
INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 1, 5, 'Excellent guide, very thorough coverage of Oracle certification.',
       (SELECT person_ID FROM People WHERE Email = 'alice@gmail.com'), '0782140661';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 2, 4, 'Great overview of data warehousing concepts. Well structured.',
       (SELECT person_ID FROM People WHERE Email = 'bob@yahoo.com'), '0471200247';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 3, 3, 'Decent read but felt a bit dated in its examples.',
       (SELECT person_ID FROM People WHERE Email = 'charlie@hotmail.com'), '1558605525';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 4, 5, 'Pratchett at his best. Hilarious and thought-provoking.',
       (SELECT person_ID FROM People WHERE Email = 'alice@gmail.com'), '0060502935';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 5, 4, 'Solid SQL reference. Kept it on my desk for months.',
       (SELECT person_ID FROM People WHERE Email = 'bob@yahoo.com'), '0072227885';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 6, 2, 'Disappointed. Content was too basic for an experienced DBA.',
       (SELECT person_ID FROM People WHERE Email = 'diana@outlook.com'), '0072227885';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 7, 5, 'One of the best data mining textbooks I have read.',
       (SELECT person_ID FROM People WHERE Email = 'evan@gmail.com'), '1558605525';

INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 8, 4, 'Very useful for understanding dimensional modeling in practice.',
       (SELECT person_ID FROM People WHERE Email = 'fiona@gmail.com'), '0471200247';
