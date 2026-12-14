import io
import unittest
from contextlib import redirect_stdout
from unittest.mock import Mock, patch

from pglast import parse_sql
import llm
import ssh_client
from sql_filter import extract_select


class Integration(unittest.TestCase):
    def test_prompts_and_samples(self):
        with patch.object(llm, "_generate") as generate:
            llm.generate_sql("Count applications")
            text = generate.call_args.args[0]
            self.assertIn("INSERT INTO hmda_test.", text)
            self.assertIn("Count applications", text)
            parse_sql(text[text.index("CREATE TABLE"):text.index("Examples of question")])
            examples = [block.split("\n", 1)[1] for block in text.split("\n\n")
                        if block.startswith("For ") and "\nSELECT " in block]
            self.assertEqual(len(examples), 5)
            for sql in examples:
                self.assertEqual(extract_select(sql), sql)
            llm.summarize("Example question", "SELECT 22", "sample data")
            for value in ("Example question", "SELECT 22", "sample data"):
                self.assertIn(value, generate.call_args.args[0])

    def test_ssh_argument(self):
        import shlex
        connection = Mock()
        stdout, stderr = Mock(), Mock()
        stdout.channel.recv_exit_status.return_value = 0
        stdout.read.return_value = b"n\n1\n"
        stderr.read.return_value = b""
        connection.exec_command.return_value = Mock(), stdout, stderr
        sql = "SELECT 'owner''s application';"
        self.assertEqual(ssh_client.run_select(connection, sql), "n\n1")
        self.assertEqual(shlex.split(connection.exec_command.call_args.args[0])[-1], sql)

    def test_remote_output(self):
        import sys
        with patch.dict(sys.modules, {"psycopg2": Mock()}):
            import ilab_script as remote
            from unittest.mock import MagicMock
            db = MagicMock()
            remote.psycopg2.connect.return_value = db
            cur = db.cursor.return_value.__enter__.return_value
            cur.description = [("label",), ("n",)]
            cur.__iter__.return_value = iter([("A | B", 12)])
            output = io.StringIO()
            with redirect_stdout(output):
                self.assertEqual(remote.main(["script", "SELECT 1"]), 0)
            db.set_session.assert_called_once_with(readonly=True)
            self.assertEqual(output.getvalue(), 'label|n\n"A | B"|12\n')
            db.close.assert_called_once()
