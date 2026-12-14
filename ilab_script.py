import sys
import psycopg2
import pandas as pd
from sql_filter import extract_select

if len(sys.argv) < 2:
    print("provide sql query")
    sys.exit(1)

try:
    query = extract_select(sys.argv[1])
except ValueError as e:
    print(f"INVALID QUERY: {e}", file=sys.stderr)
    sys.exit(1)

conn = None
cursor = None
try:
    conn = psycopg2.connect(
        host="postgres.cs.rutgers.edu",
        database="sa2078",
        user="stp101",
        port=5432,
    )
    conn.set_session(readonly=True)
    cursor = conn.cursor()
    cursor.execute(query)
    rows = cursor.fetchall()
    columns = [desc[0] for desc in cursor.description]
    df = pd.DataFrame(rows, columns=columns)
    print(df.to_csv(index=False, sep="|"), end="")
except psycopg2.Error as e:
    print(f"DATABASE ERROR: {e}", file=sys.stderr)
    sys.exit(1)
finally:
    if cursor is not None:
        cursor.close()
    if conn is not None:
        conn.close()
