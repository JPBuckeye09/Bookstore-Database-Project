
-- a. Titles of all books by Pratchett that cost less than $10

SELECT B.Title
FROM Book B, Writes W, Author A, People P
WHERE B.ISBN = W.ISBN
AND W.author_ID = A.person_ID
AND A.person_ID = P.person_ID
AND P.last_name = 'Pratchett'
AND B.Price < 10;



-- b. Titles and purchase dates for a single customer

SELECT B.Title, O.order_date
FROM Orders O, Order_Item OI, Book B, Customer C, People P
WHERE O.order_ID = OI.order_ID
AND OI.ISBN = B.ISBN
AND O.customer_ID = C.person_ID
AND C.person_ID = P.person_ID
AND P.email = 'alice@gmail.com';



-- c. Titles, ISBN's, and quantities for books with less than 5 copies in stock

SELECT B.Title, S.ISBN, S.quantity
FROM Stock S, Book B
WHERE S.ISBN = B.ISBN
AND S.quantity < 5;



-- d. Customers who purchased Pratchett books and the titles they bought

SELECT P2.first_name, P2.last_name, B.Title
FROM People P1, Author A, Writes W, Book B,
Order_Item OI, Orders O, Customer C, People P2
WHERE P1.person_ID = A.person_ID
AND A.person_ID = W.author_ID
AND W.ISBN = B.ISBN
AND B.ISBN = OI.ISBN
AND OI.order_ID = O.order_ID
AND O.customer_ID = C.person_ID
AND C.person_ID = P2.person_ID
AND P1.last_name = 'Pratchett';



-- e. Total number of books purchased by a single customer

SELECT O.customer_ID, P.first_name, P.last_name, SUM(OI.quantity) AS total_books
FROM Orders O, Order_Item OI, Customer C, People P
WHERE O.order_ID = OI.order_ID
AND O.customer_ID = C.person_ID
AND C.person_ID = P.person_ID
AND P.email = 'alice@gmail.com'
GROUP BY O.customer_ID, P.first_name, P.last_name;



-- f. Customer who purchased the most books and their total

SELECT P.first_name, P.last_name, SUM(OI.quantity) AS total_books
FROM People P, Customer C, Orders O, Order_Item OI
WHERE P.person_ID = C.person_ID
AND C.person_ID = O.customer_ID
AND O.order_ID = OI.order_ID
GROUP BY P.person_ID, P.first_name, P.last_name
HAVING SUM(OI.quantity) = (
    SELECT MAX(total_books)
    FROM (
        SELECT SUM(OI2.quantity) AS total_books
        FROM Customer C2, Orders O2, Order_Item OI2
        WHERE C2.person_ID = O2.customer_ID
        AND O2.order_ID = OI2.order_ID
        GROUP BY C2.person_ID
    ) AS totals
);



-- g. Total dollar amount spent by each customer

SELECT P.first_name, P.last_name, ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_spent
FROM People P, Customer C, Orders O, Order_Item OI
WHERE P.person_ID = C.person_ID
AND C.person_ID = O.customer_ID
AND O.order_ID = OI.order_ID
GROUP BY P.person_ID, P.first_name, P.last_name;



-- h. Customers who spent more than average

SELECT P.first_name, P.last_name, ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_spent
FROM People P, Customer C, Orders O, Order_Item OI
WHERE P.person_ID = C.person_ID
AND C.person_ID = O.customer_ID
AND O.order_ID = OI.order_ID
GROUP BY P.person_ID, P.first_name, P.last_name
HAVING SUM(OI.quantity * OI.unit_price) > (
    SELECT AVG(total_spent)
    FROM (
        SELECT SUM(OI2.quantity * OI2.unit_price) AS total_spent
        FROM Customer C2, Orders O2, Order_Item OI2
        WHERE C2.person_ID = O2.customer_ID
        AND O2.order_ID = OI2.order_ID
        GROUP BY C2.person_ID
    )
);



-- i. Titles and total copies sold

SELECT B.Title, SUM(OI.quantity) AS total_copies
FROM Book B, Order_Item OI
WHERE B.ISBN = OI.ISBN
GROUP BY B.ISBN, B.Title
ORDER BY total_copies DESC;



-- j. Titles and total revenue

SELECT B.Title, ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_revenue
FROM Book B, Order_Item OI
WHERE B.ISBN = OI.ISBN
GROUP BY B.ISBN, B.Title
ORDER BY total_revenue DESC;



-- k. Most popular author(s)

SELECT P.first_name, P.last_name, SUM(OI.quantity) AS total_books_sold
FROM People P, Author A, Writes W, Order_Item OI
WHERE P.person_ID = A.person_ID
AND A.person_ID = W.author_ID
AND W.ISBN = OI.ISBN
GROUP BY P.person_ID, P.first_name, P.last_name
HAVING SUM(OI.quantity) = (
    SELECT MAX(total_books)
    FROM (
        SELECT SUM(OI2.quantity) AS total_books
        FROM Writes W2, Order_Item OI2
        WHERE W2.ISBN = OI2.ISBN
        GROUP BY W2.author_ID
    )
);



-- l. Most profitable author(s)

SELECT P.first_name, P.last_name, ROUND(SUM(OI.quantity * OI.unit_price), 2) AS total_revenue
FROM People P, Author A, Writes W, Order_Item OI
WHERE P.person_ID = A.person_ID
AND A.person_ID = W.author_ID
AND W.ISBN = OI.ISBN
GROUP BY P.person_ID, P.first_name, P.last_name
HAVING SUM(OI.quantity * OI.unit_price) = (
    SELECT MAX(total_rev)
    FROM (
        SELECT SUM(OI2.quantity * OI2.unit_price) AS total_rev
        FROM Writes W2, Order_Item OI2
        WHERE W2.ISBN = OI2.ISBN
        GROUP BY W2.author_ID
    )
);



-- m. Customers who purchased from most profitable author(s)

SELECT DISTINCT P.first_name, P.last_name
FROM People P, Customer C, Orders O, Order_Item OI, Writes W
WHERE P.person_ID = C.person_ID
AND C.person_ID = O.customer_ID
AND O.order_ID = OI.order_ID
AND OI.ISBN = W.ISBN
AND W.author_ID IN (
    SELECT W2.author_ID
    FROM Writes W2, Order_Item OI2
    WHERE W2.ISBN = OI2.ISBN
    GROUP BY W2.author_ID
    HAVING SUM(OI2.quantity * OI2.unit_price) = (
        SELECT MAX(total_rev)
        FROM (
            SELECT SUM(OI3.quantity * OI3.unit_price) AS total_rev
            FROM Writes W3, Order_Item OI3
            WHERE W3.ISBN = OI3.ISBN
            GROUP BY W3.author_ID
        )
    )
);



-- n. Authors purchased by high-spenders

SELECT DISTINCT P2.first_name, P2.last_name
FROM People P1, Customer C, Orders O, Order_Item OI, Writes W, Author A, People P2
WHERE P1.person_ID = C.person_ID
AND C.person_ID = O.customer_ID
AND O.order_ID = OI.order_ID
AND OI.ISBN = W.ISBN
AND W.author_ID = A.person_ID
AND A.person_ID = P2.person_ID
AND P1.person_ID IN (
    SELECT C2.person_ID
    FROM Customer C2, Orders O2, Order_Item OI2
    WHERE C2.person_ID = O2.customer_ID
    AND O2.order_ID = OI2.order_ID
    GROUP BY C2.person_ID
    HAVING SUM(OI2.quantity * OI2.unit_price) > (
        SELECT AVG(total_spent)
        FROM (
            SELECT SUM(OI3.quantity * OI3.unit_price) AS total_spent
            FROM Customer C3, Orders O3, Order_Item OI3
            WHERE C3.person_ID = O3.customer_ID
            AND O3.order_ID = OI3.order_ID
            GROUP BY C3.person_ID
        )
    )
);
