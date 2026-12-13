import sys
import psycopg2
import pandas as pd

if len(sys.argv)<2:
    print("provide sql query")
    sys.exit(1)

query = sys.argv[1]
try:
    conn = psycopg2.connect(
        host="postgres.cs.rutgers.edu",
        database = "nba43",
        user = 'nba43',
        port=5432
    )

    conn.set_session(readonly=True)

    cursor = conn.cursor()
    cursor.execute(query)

    rows = cursor.fetchall()
    columns = [desc[0] for desc in cursor.description]

    df = pd.DataFrame(rows, columns=columns)
    print(df.to_string(index=False))

except psycopg2.Error as e:
    print(f"DATABASE ERROR: {e}", file=sys.stderr)
    sys.exit(1)

finally:
    if cursor is not None:
        cursor.close()
    if conn is not None:
        conn.close()



