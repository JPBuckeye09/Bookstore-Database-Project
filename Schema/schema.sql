-- Please see instructions at the top of data.sql to see how to build the database from scratch

-- Enable foreign key support
PRAGMA foreign_keys = ON;

-- Table: People
CREATE TABLE People (
    person_ID   INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name  VARCHAR NOT NULL,
    last_name   VARCHAR NOT NULL,
    middle_name VARCHAR,
    Email       VARCHAR UNIQUE,
    Phone       VARCHAR
);

-- Table: Customer
CREATE TABLE Customer (
    person_ID INTEGER NOT NULL,
    Address   VARCHAR,
    PRIMARY KEY(person_ID),
    FOREIGN KEY(person_ID) REFERENCES People(person_ID)
);

-- Table: Author
CREATE TABLE Author (
    person_ID INTEGER NOT NULL,
    Website   VARCHAR,
    PRIMARY KEY(person_ID),
    FOREIGN KEY(person_ID) REFERENCES People(person_ID)
);

-- Table: Publisher
CREATE TABLE Publisher (
    publisher_ID INTEGER PRIMARY KEY AUTOINCREMENT,
    Company      VARCHAR NOT NULL,
    Website      VARCHAR
);

-- Table: Book
CREATE TABLE Book (
    ISBN         VARCHAR NOT NULL,
    Title        VARCHAR NOT NULL,
    Year         INTEGER,
    Category     VARCHAR,
    Price        REAL CHECK(Price >= 0),
    publisher_ID INTEGER,
    PRIMARY KEY(ISBN),
    FOREIGN KEY(publisher_ID) REFERENCES Publisher(publisher_ID)
);

-- Table: Orders
CREATE TABLE Orders (
    order_ID     INTEGER NOT NULL,
    order_date   DATE,
    order_status VARCHAR NOT NULL DEFAULT 'Pending',
    customer_ID  INTEGER NOT NULL,
    PRIMARY KEY(order_ID),
    FOREIGN KEY(customer_ID) REFERENCES Customer(person_ID)
);

-- Table: Order_Item
CREATE TABLE Order_Item (
    order_ID   INTEGER NOT NULL,
    ISBN       VARCHAR NOT NULL,
    quantity   INTEGER NOT NULL DEFAULT 1 CHECK(quantity > 0),
    unit_price REAL    NOT NULL CHECK(unit_price >= 0),
    PRIMARY KEY(order_ID, ISBN),
    FOREIGN KEY(order_ID) REFERENCES Orders(order_ID),
    FOREIGN KEY(ISBN)     REFERENCES Book(ISBN)
);

-- Table: Review
CREATE TABLE Review (
    review_id     INTEGER NOT NULL,
    review_rating INTEGER NOT NULL CHECK(review_rating BETWEEN 1 AND 5),
    review_text   VARCHAR,
    customer_ID   INTEGER NOT NULL,
    ISBN          VARCHAR NOT NULL,
    PRIMARY KEY(review_id),
    FOREIGN KEY(customer_ID) REFERENCES Customer(person_ID),
    FOREIGN KEY(ISBN)        REFERENCES Book(ISBN)
);

-- Table: Writes
CREATE TABLE Writes (
    author_ID INTEGER NOT NULL,
    ISBN      VARCHAR NOT NULL,
    PRIMARY KEY(author_ID, ISBN),
    FOREIGN KEY(author_ID) REFERENCES Author(person_ID),
    FOREIGN KEY(ISBN)      REFERENCES Book(ISBN)
);

-- Table: Stock
CREATE TABLE Stock (
    ISBN     VARCHAR NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0 CHECK(quantity >= 0),
    PRIMARY KEY(ISBN),
    FOREIGN KEY(ISBN) REFERENCES Book(ISBN)
);
