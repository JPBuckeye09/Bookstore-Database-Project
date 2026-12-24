# ETL Report — BitsAndBooks Bookstore Database

## Overview

The ETL process loads data from a provided CSV file (`Proj Data Unix.csv`) into the normalized SQLite schema defined in `schema.sql`. The process uses a staging table approach: raw CSV rows are first imported into a flat staging table, then distributed into the normalized application tables via SQL INSERT statements. The staging table is dropped once loading is complete.

## Step 1: Staging Table Import

A temporary table `staging_raw` is created with seven columns matching the CSV structure: ISBN, Title, Authors, Publisher, Year, Price, and Category. The CSV contains 141 data rows plus two header rows (a title row and a column header row), which are skipped using the `--skip 2` option on SQLite's `.import` command. The CSV was exported from Excel and includes three trailing empty columns, which SQLite ignores during import (producing harmless "expected 7 columns but found 10" warnings that do not affect data correctness).

## Step 2: Publisher Normalization

Distinct publisher names are selected from staging rows that have a non-empty ISBN (primary book rows). This avoids inserting duplicate publisher records. **Result: 24 publishers loaded.**

## Step 3: Author Name Parsing and People Population

Author names are stored as a single string in the CSV (e.g., "Terry Pratchett"). Each name is split on the first space: everything before the first space becomes `first_name`, and everything from the first space onward becomes `last_name`. This handles multi-word last names and middle initials correctly (e.g., "Angela C. Buraglia" → first="Angela", last="C. Buraglia"). Queries that filter on `last_name` (e.g., `last_name = 'Pratchett'`) work correctly with this approach. **Result: 107 authors inserted into People and Author.**

## Step 4: Book Loading

Only rows with a non-empty ISBN are treated as book records. Two transformations are applied during loading:

- **Price cleaning**: The leading `$` character is stripped from price strings (e.g., `"$34.99"` → `34.99`) using SQLite's `REPLACE()` function before casting to REAL.
- **Year casting**: Year values are cast from TEXT to INTEGER.

One duplicate ISBN (`0743206061`) appears in the CSV and is silently skipped via `INSERT OR IGNORE`. **Result: 108 books loaded.**

## Step 5: Stock Initialization

Each book is assigned a default stock quantity of 10 copies. Selected titles are then adjusted to simulate realistic low-stock conditions (quantities of 2–5). **Result: 108 stock records created.**

## Step 6: Writes Table — Multi-Author Handling

The CSV stores co-authors as continuation rows with an empty ISBN field immediately below their book's primary row. To associate each author row with the correct book, the ETL uses SQLite's `rowid` to find the nearest preceding row that has a non-empty ISBN. This correctly links all co-authors to their book even when a book has five or more authors. **Result: 141 author-book links inserted into Writes** (more than 108 because many books have multiple authors).

## Step 7: Sample Customer and Order Data

After the CSV data is loaded, sample data is inserted manually to support the required queries:

- **6 customers** with realistic names, email addresses, phone numbers, and addresses
- **10 orders** with varied statuses: Delivered, Shipped, Processing, and Pending
- **19 order line items** spread across the 10 orders
- **8 reviews** across different customers and books, with ratings from 1–5

## Data Integrity

After loading, `PRAGMA foreign_key_check` returns zero violations. All CHECK constraints are enforced at the schema level: `review_rating` is restricted to 1–5, `quantity` in Order_Item and Stock must be positive, and `Price` must be non-negative. No NULL values exist in NOT NULL columns.

## Summary

| Table       | Records Loaded |
| ----------- | -------------- |
| Publisher   | 24             |
| People      | 113            |
| Author      | 107            |
| Customer    | 6              |
| Book        | 108            |
| Stock       | 108            |
| Writes      | 141            |
| Orders      | 10             |
| Order_Item  | 19             |
| Review      | 8              |
