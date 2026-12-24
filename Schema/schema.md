Book Store Relational Schema:

People(**person\_ID \[int\]**, first\_name \[string, NOT NULL\], last\_name \[string, NOT NULL\], middle\_name \[string\], Email \[string, UNIQUE\], Phone \[USA phone number\])

Customer(**person\_ID \[int\]**, Address \[string\])

* person\_ID is foreign key referencing People

Publisher(**publisher\_ID \[int\]**, Company \[string, NOT NULL\], Website \[string\])

Author(**person\_ID \[int\]**, Website \[string\])

* person\_ID is foreign key referencing People

Book(**ISBN \[string\]**, Title \[string, NOT NULL\], Year \[int\], Category \[string\], Price \[float, CHECK >= 0\], publisher\_ID \[int\])

* publisher\_ID is foreign key referencing Publisher(publisher\_ID)

Orders(**order\_ID \[int\]**, order\_date \[date\], order\_status \[string, NOT NULL, DEFAULT 'Pending'\], customer\_ID \[int, NOT NULL\])

* customer\_ID is foreign key referencing Customer(person\_ID)

Order\_Item(**order\_ID \[int\], ISBN \[string\],** quantity \[int, NOT NULL, CHECK > 0\], unit\_price \[float, NOT NULL, CHECK >= 0\])

* order\_ID is foreign key referencing Orders(order\_ID)
* ISBN is foreign key referencing Book(ISBN)

Review(**review\_id \[int\]**, review\_rating \[int, NOT NULL, CHECK 1–5\], review\_text \[string\], customer\_ID \[int, NOT NULL\], ISBN \[string, NOT NULL\])

* customer\_ID is foreign key referencing Customer(person\_ID)
* ISBN is foreign key referencing Book(ISBN)

Writes(**author\_ID \[int\], ISBN \[string\]**)

* author\_ID is foreign key referencing Author(person\_ID)
* ISBN is foreign key referencing Book(ISBN)

Stock(**ISBN \[string\]**, quantity \[int, NOT NULL, DEFAULT 0, CHECK >= 0\])

* ISBN is foreign key referencing Book(ISBN)

Schema Design Notes:

* Data types for each attribute are enclosed in square brackets \[\]. Constraints such as NOT NULL, UNIQUE, DEFAULT, and CHECK are noted alongside each attribute where applicable.
* Many to many relationships: We only had one many to many relationship in our ER diagram between Author and Book. To handle this, we created a new relation titled "Writes" that takes the primary keys from Author and Book and uses those as foreign keys in the new "Writes" relation.
* Surrogate keys are used for Publisher (publisher\_ID) and Orders (order\_ID), as these entities have no natural candidate key suitable as a primary key. All other tables use natural keys (person\_ID shared from People, ISBN for Book, composite keys for Order\_Item and Writes).
* Additional integrity constraints added: review\_rating is restricted to values 1–5 via CHECK; quantity in Order\_Item and Stock must be positive; Price must be non-negative; Email in People is UNIQUE; customer\_ID and ISBN in Review, and customer\_ID in Orders, are NOT NULL since an order or review without a customer or book is meaningless.
