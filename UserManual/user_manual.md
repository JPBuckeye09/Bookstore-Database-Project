# Bookstore Database User Manual

## Overview

This database models a bookstore system including people (customers and authors), books, publishers, orders, inventory, and reviews. It is intended for developers building applications that read from and write to this schema.

All foreign key constraints must be respected when inserting or deleting data. Run `PRAGMA foreign_keys = ON;` at the start of every session to enforce referential integrity in SQLite.

---

## People

### Real-World Meaning

Represents any individual in the system. Both customers and authors are stored here first, then linked to their respective role tables.

### Attributes

- **person_ID** (int, PRIMARY KEY, AUTOINCREMENT) – unique identifier, assigned automatically
- **first_name** (string, NOT NULL) – first name
- **last_name** (string, NOT NULL) – last name
- **middle_name** (string, nullable) – optional middle name
- **Email** (string, UNIQUE, nullable) – email address; must be unique across all people
- **Phone** (string, nullable) – USA phone number

### Usage

Insert a record here before creating a Customer or Author. Do not delete if referenced by Customer or Author.

```sql
-- Add a new person
INSERT INTO People (first_name, last_name, Email, Phone)
VALUES ('Jane', 'Doe', 'jane@example.com', '614-555-0199');

-- Look up a person by email
SELECT * FROM People WHERE Email = 'jane@example.com';
```

---

## Customer

### Real-World Meaning

Represents a bookstore customer. Extends People with a shipping address.

### Attributes

- **person_ID** (int, PRIMARY KEY, FOREIGN KEY → People) – shared with People; not null
- **Address** (string, nullable) – customer mailing address

### Usage

Insert only after the corresponding People record exists. Delete child records (Orders, Reviews) before deleting a Customer.

```sql
-- Add a new customer (People record must exist first)
INSERT INTO Customer (person_ID, Address)
SELECT person_ID, '100 High St, Columbus, OH 43201'
FROM People WHERE Email = 'jane@example.com';

-- Find all customers with their names
SELECT P.first_name, P.last_name, C.Address
FROM Customer C JOIN People P ON C.person_ID = P.person_ID;
```

---

## Author

### Real-World Meaning

Represents a book author. Extends People with an optional website.

### Attributes

- **person_ID** (int, PRIMARY KEY, FOREIGN KEY → People) – shared with People; not null
- **Website** (string, nullable) – author's personal or professional website

### Usage

Insert after the People record exists. One person can be both a Customer and an Author (overlapping specialization).

```sql
-- Add a new author
INSERT INTO Author (person_ID, Website)
SELECT person_ID, 'https://janedoe.com'
FROM People WHERE Email = 'jane@example.com';

-- List all authors and their books
SELECT P.first_name, P.last_name, B.Title
FROM Author A
JOIN People P ON A.person_ID = P.person_ID
JOIN Writes W ON A.person_ID = W.author_ID
JOIN Book B ON W.ISBN = B.ISBN;
```

---

## Publisher

### Real-World Meaning

Represents a publishing company. Publisher is independent of the People hierarchy — it is a company, not a person.

### Attributes

- **publisher_ID** (int, PRIMARY KEY, AUTOINCREMENT) – surrogate key assigned automatically
- **Company** (string, NOT NULL) – publisher's company name
- **Website** (string, nullable) – publisher's website

### Usage

Must exist before inserting Books that reference it.

```sql
-- Add a new publisher
INSERT INTO Publisher (Company, Website)
VALUES ('O''Reilly Media', 'https://oreilly.com');

-- Find all books by a publisher
SELECT B.Title, B.Year
FROM Book B JOIN Publisher P ON B.publisher_ID = P.publisher_ID
WHERE P.Company = 'O''Reilly Media';
```

---

## Book

### Real-World Meaning

Represents a book sold in the store.

### Attributes

- **ISBN** (string, PRIMARY KEY) – international standard book number; treated as a string to preserve leading zeroes
- **Title** (string, NOT NULL) – book title
- **Year** (int, nullable) – publication year
- **Category** (string, nullable) – genre or subject category
- **Price** (float, CHECK >= 0, nullable) – retail price in USD
- **publisher_ID** (int, FOREIGN KEY → Publisher, nullable) – the book's publisher

### Usage

Insert only if the publisher already exists. Cannot delete if referenced by Orders, Reviews, Writes, or Stock.

```sql
-- Add a new book
INSERT INTO Book (ISBN, Title, Year, Category, Price, publisher_ID)
SELECT '9780596517748', 'JavaScript: The Good Parts', 2008, 'Programming', 29.99, publisher_ID
FROM Publisher WHERE Company = 'O''Reilly Media';

-- Find all books under $15
SELECT Title, Price FROM Book WHERE Price < 15 ORDER BY Price;
```

---

## Stock

### Real-World Meaning

Represents the inventory count for each book. One record per book.

### Attributes

- **ISBN** (string, PRIMARY KEY, FOREIGN KEY → Book) – references the book
- **quantity** (int, NOT NULL, DEFAULT 0, CHECK >= 0) – number of copies currently in stock

### Usage

Insert after the Book record exists. Update when copies are sold or restocked.

```sql
-- Check books with low stock
SELECT B.Title, S.ISBN, S.quantity
FROM Stock S JOIN Book B ON S.ISBN = B.ISBN
WHERE S.quantity < 5
ORDER BY S.quantity;

-- Restock a book
UPDATE Stock SET quantity = quantity + 20 WHERE ISBN = '0782140661';
```

---

## Orders

### Real-World Meaning

Represents a purchase transaction made by a customer.

### Attributes

- **order_ID** (int, PRIMARY KEY) – unique order identifier
- **order_date** (date, nullable) – date the order was placed
- **order_status** (string, NOT NULL, DEFAULT 'Pending') – current status: Pending, Processing, Shipped, or Delivered
- **customer_ID** (int, NOT NULL, FOREIGN KEY → Customer) – the customer who placed the order

### Usage

Insert after the Customer exists. Valid statuses are: `Pending`, `Processing`, `Shipped`, `Delivered`.

```sql
-- Place a new order
INSERT INTO Orders (order_ID, order_date, order_status, customer_ID)
SELECT 11, '2024-11-01', 'Pending', person_ID
FROM People WHERE Email = 'jane@example.com';

-- View all orders for a customer
SELECT O.order_ID, O.order_date, O.order_status
FROM Orders O JOIN People P ON O.customer_ID = P.person_ID
WHERE P.Email = 'alice@gmail.com';
```

---

## Order_Item

### Real-World Meaning

Represents a specific book line within an order. Resolves the many-to-many relationship between Orders and Book.

### Attributes

- **order_ID** (int, PRIMARY KEY, FOREIGN KEY → Orders) – part of composite key
- **ISBN** (string, PRIMARY KEY, FOREIGN KEY → Book) – part of composite key
- **quantity** (int, NOT NULL, DEFAULT 1, CHECK > 0) – number of copies ordered
- **unit_price** (float, NOT NULL, CHECK >= 0) – price per copy at time of purchase (snapshot to handle future price changes)

### Usage

Insert after both the Order and Book exist. The composite primary key (order_ID, ISBN) prevents the same book from appearing twice in one order.

```sql
-- Add a book to an order
INSERT INTO Order_Item (order_ID, ISBN, quantity, unit_price)
VALUES (11, '9780596517748', 1, 29.99);

-- Calculate total for an order
SELECT SUM(quantity * unit_price) AS order_total
FROM Order_Item WHERE order_ID = 11;
```

---

## Review

### Real-World Meaning

Represents a customer's written review and numeric rating for a book.

### Attributes

- **review_id** (int, PRIMARY KEY) – unique review identifier
- **review_rating** (int, NOT NULL, CHECK BETWEEN 1 AND 5) – star rating from 1 (worst) to 5 (best)
- **review_text** (string, nullable) – written review body
- **customer_ID** (int, NOT NULL, FOREIGN KEY → Customer) – the reviewing customer
- **ISBN** (string, NOT NULL, FOREIGN KEY → Book) – the reviewed book

### Usage

Insert after both the Customer and Book exist. Rating must be an integer between 1 and 5 — the database will reject values outside this range.

```sql
-- Add a review
INSERT INTO Review (review_id, review_rating, review_text, customer_ID, ISBN)
SELECT 9, 5, 'Fantastic introduction to JavaScript.',
       (SELECT person_ID FROM People WHERE Email = 'jane@example.com'),
       '9780596517748';

-- Average rating per book
SELECT B.Title, ROUND(AVG(R.review_rating), 2) AS avg_rating, COUNT(*) AS num_reviews
FROM Review R JOIN Book B ON R.ISBN = B.ISBN
GROUP BY R.ISBN, B.Title
ORDER BY avg_rating DESC;
```

---

## Writes

### Real-World Meaning

Resolves the many-to-many relationship between Author and Book. One record per (author, book) pair.

### Attributes

- **author_ID** (int, PRIMARY KEY, FOREIGN KEY → Author) – part of composite key
- **ISBN** (string, PRIMARY KEY, FOREIGN KEY → Book) – part of composite key

### Usage

Insert after both Author and Book exist. Supports books with multiple authors and authors with multiple books.

```sql
-- Link an author to a book
INSERT INTO Writes (author_ID, ISBN)
SELECT person_ID, '9780596517748'
FROM People WHERE Email = 'jane@example.com';

-- List all co-authors for a book
SELECT P.first_name, P.last_name
FROM Writes W JOIN Author A ON W.author_ID = A.person_ID
JOIN People P ON A.person_ID = P.person_ID
WHERE W.ISBN = '0782140661';
```

---

## General Instructions for Developers

### Adding Records (correct insertion order)

1. Insert into **People** first (required before Customer or Author)
2. Insert into **Publisher** (required before Book)
3. Insert into **Customer** or **Author** (reference People)
4. Insert into **Book** (references Publisher)
5. Insert into **Stock** (references Book)
6. Insert into **Orders** (references Customer)
7. Insert into **Order_Item** (references Orders and Book)
8. Insert into **Review** (references Customer and Book)
9. Insert into **Writes** (references Author and Book)

### Removing Records (correct deletion order)

1. Delete **Order_Item**, **Review**, **Writes** (leaf tables — no dependents)
2. Delete **Orders**, **Stock** (reference Book and Customer)
3. Delete **Book** (references Publisher)
4. Delete **Customer**, **Author** (reference People)
5. Delete **People**, **Publisher** (root tables)

### Key Notes

- Always run `PRAGMA foreign_keys = ON;` at the start of each session — SQLite does not enforce FK constraints by default
- ISBN must always be treated as a string (VARCHAR) — numeric casting will drop leading zeroes
- Composite keys in Order_Item and Writes enforce uniqueness automatically
- Customer and Author both depend on People; a person can be both
- Publisher is a company entity, not a subtype of People
- `order_status` should be one of: `Pending`, `Processing`, `Shipped`, `Delivered`
- `review_rating` is constrained to integers 1–5 by the database schema
