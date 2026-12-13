import unittest
from sql_filter import extract_select


class FilterTests(unittest.TestCase):
    def test_fence(self):
        self.assertEqual(extract_select("Here you go:\n```SQL\nSELECT 1;\n```\nDone."), "SELECT 1;")

    def test_strings(self):
        sql = "SELECT '; DROP' AS label, $$a;b$$ AS note;"
        self.assertEqual(extract_select("SQL Query: " + sql), sql)

    def test_aggregate(self):
        sql = "WITH t AS (SELECT 2 AS n) SELECT SUM(n) FROM t;"
        self.assertEqual(extract_select(sql), sql)

    def test_rejections(self):
        for raw in [None, "", "-- no query", "SELECT FROM", "VALUES (1)", "TABLE t", "DELETE FROM t",
                    "SELECT 1; SELECT 2", "SELECT 1; DROP TABLE t",
                    "SELECT * INTO temp_t FROM t", "SELECT * FROM t FOR UPDATE",
                    "WITH x AS (DELETE FROM t RETURNING *) SELECT * FROM x",
                    "SELECT pg_sleep(1)", "SELECT nextval('s')", "SELECT 1\0",
                    "```sql\nSELECT 1\n```\n```sql\nSELECT 2\n```",
                    "```SELECT 1``` DROP TABLE t;"]:
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                extract_select(raw)
