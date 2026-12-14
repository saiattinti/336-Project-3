"""Run a single read-only query on iLab and emit a pipe-delimited table."""
import csv
import getpass
import os
import sys
from contextlib import closing

import psycopg2

from sql_filter import extract_select


def main(argv):
    if len(argv) != 2:
        print('Usage: python ilab_script.py "SELECT ..."', file=sys.stderr)
        return 2
    try:
        query = extract_select(argv[1])
    except ValueError as exc:
        print(f"Invalid query: {exc}", file=sys.stderr)
        return 2
    try:
        with closing(psycopg2.connect(
            host=os.getenv("PGHOST", "postgres.cs.rutgers.edu"),
            dbname=os.getenv("PGDATABASE", "sa2078"),
            user=os.getenv("PGUSER", getpass.getuser()),
            port=os.getenv("PGPORT", "5432"),
            connect_timeout=12,
            options="-c statement_timeout=60000 -c search_path=pg_catalog,hmda_test",
        )) as db:
            db.set_session(readonly=True)
            with db.cursor() as cursor:
                cursor.execute(query)
                writer = csv.writer(sys.stdout, delimiter="|", lineterminator="\n")
                writer.writerow([col[0] for col in cursor.description])
                writer.writerows(cursor)
    except psycopg2.Error as exc:
        print(f"Database error: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
