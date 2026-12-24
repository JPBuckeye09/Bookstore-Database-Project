Bits & Books Database Project

This project implements a relational database for a bookstore system using SQLite. 
The database is designed to store and manage information about books, authors, publishers, customers, orders, and reviews. 
It includes a fully normalized schema, an ETL process to load data from a provided CSV file, 
and a set of queries for retrieving and analyzing data. The project also provides supporting documentation, 
including an ERD, schema description, user manual, and query results, 
to help developers understand and work with the database. The file structure strictly follows the layout described in the
project description.



Table of Contents

1. README.txt
    Overview of the project and instructions for use

2. ERD/
    ERD.png: Visual representation of the database structure

3. Schema/
    schema.md: Description of the relational schema and table definitions
    schema.sql: Contains the SQL representation of our schema, to be used to begin building the database

4. Database/
    database.sqlite: SQLite database file
    data.sql: Script used to populate the database
    etl_report.md: Description of the ETL process used to load data
    run_queries.py: Used to run the test queries
    output.txt: The results of the test queries executed on the database
    Proj Data Unix.csv: The CSV file containing initial data such as books, authors, publishers, etc.

5. Queries/
    queries.sql: SQL queries used for analysis
    query_results.md: Output and explanations of query results

6. UserManual/
    user_manual.md: Documentation for developers on how to use the database
    