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


## Setup and Execution

### Prerequisites

The following tools are required to build and run the project:

- **[SQLite](https://www.sqlite.org/download.html)** – Includes the SQLite command-line shell, which is used to create the database and import the CSV data.
- **[Python 3](https://www.python.org/downloads/)** – Used to execute the analytical SQL queries.
- **[Visual Studio Code](https://code.visualstudio.com/)** – Recommended development environment.

The Python query runner uses Python's built-in `sqlite3` module, so no additional Python packages are required.

### 1. Clone the Repository

Clone the repository and navigate into the project directory:


### 2. Create and Open the SQLite Database
Note: A pre-populated database.sqlite file is included in the repository. If you only want to explore the existing database or run the analytical queries, you can skip Steps 2–4 and proceed directly to Step 5. If you want to build the database from scratch, delete Database/database.sqlite and follow the steps below.

The database can be created using either the SQLite command-line shell or Visual Studio Code.

**Option A: Using Visual Studio Code**

1. Open the project folder in VS Code.
2. Open the `Database` folder and create a new file named `database.sqlite` if one does not already exist.
3. Install the **SQLite** extension by Alex Covizzi from the VS Code Marketplace.
4. Press `Ctrl + Shift + P` to open the Command Palette.
5. Search for and select `SQLite: Open Database`.
6. Select `Database/database.sqlite` to open it in the SQLite Explorer.

**Option B: Using the SQLite Command-Line Shell**

From the project root directory, execute:

```bash
sqlite3 Database/database.sqlite
```

SQLite automatically creates the database file if it does not already exist. Enter `.quit` to exit the SQLite shell.

### 3. Create the Database Schema

From the project root directory, execute:

```bash
sqlite3 Database/database.sqlite ".read Schema/schema.sql"
```

This executes the schema script, creating the project's 10 relational tables and defining their primary keys, foreign keys, and integrity constraints.

### 4. Import and Populate the Database

Execute the following command from the project root directory:

```bash
sqlite3 Database/database.sqlite ".read Database/data.sql"
```

The data script performs the following operations:

- Imports the original bookstore CSV dataset into a temporary staging table.
- Transforms and distributes the imported data into the normalized relational tables.
- Populates books, authors, publishers, inventory, and author-book relationships.
- Inserts sample customers, orders, order items, and reviews.

**Note:** The CSV file must remain in the `Database` folder because the import script references its location.

### 5. Execute the Analytical Queries

The project includes a Python script that executes the SQL statements in `Queries/queries.sql` and writes their results to `Database/output.txt`.

Navigate into the `Database` directory:

```bash
cd Database
```

Run the query execution script:

```bash
python run_queries.py
```

On Windows, `py run_queries.py` can also be used if the Python launcher is installed.

The resulting `output.txt` file contains each executed query and its corresponding results.

### 6. Explore the Database

After creating and populating the database, use the SQLite extension in VS Code to explore the database tables and inspect their contents.

The project includes the following tables:

- People
- Customer
- Author
- Publisher
- Book
- Orders
- Order_Item
- Review
- Writes
- Stock

### Rebuilding the Database

To rebuild the database from scratch, first delete the existing `Database/database.sqlite` file. Then repeat Steps 2–5.

This is necessary because the schema script creates new tables and is not designed to run against an existing populated database.
    
