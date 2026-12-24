import sqlite3

conn = sqlite3.connect("database.sqlite")
cursor = conn.cursor()

with open("../Queries/queries.sql", "r") as f:
    queries = f.read().split(";")

with open("output.txt", "w") as out:
    for q in queries:
        q = q.strip()
        if q:
            out.write("QUERY:\n" + q + "\n\n")
            try:
                cursor.execute(q)
                rows = cursor.fetchall()
                for r in rows:
                    out.write(str(r) + "\n")
            except Exception as e:
                out.write("ERROR: " + str(e) + "\n")
            out.write("\n-------------------\n\n")

conn.close()
print("Done → output.txt created")