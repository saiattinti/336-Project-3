import sys
import unittest
from unittest.mock import Mock, patch

from streamlit.testing.v1 import AppTest

from app import table_frame
from examples import EXAMPLES


class InterfaceTests(unittest.TestCase):
    def test_numeric_sort_and_codes(self):
        df = table_frame("code | total\n-----+------\n01 | 10\n02 | 2\n(2 rows)")
        self.assertEqual(df.sort_values("total").code.tolist(), ["02", "01"])

    def test_pipe_and_nulls(self):
        df = table_frame('first|label|last\n|"A | B"|\n')
        self.assertEqual(df.shape, (1, 3))
        self.assertEqual(df.label.iloc[0], "A | B")

    def test_empty(self):
        self.assertTrue(table_frame("name\n----\n(0 rows)").empty)

    def test_examples(self):
        ui = AppTest.from_file("../app.py").run()
        ui.radio[0].set_value("Offline examples").run()
        ui.toggle[0].set_value(True).run()
        for q, (sql, _, answer) in EXAMPLES.items():
            ui.selectbox[0].set_value(q).run()
            ui.button[0].click().run()
            self.assertFalse(ui.exception)
            self.assertEqual(ui.code[0].value, q)
            self.assertEqual(ui.code[1].value, sql)
            self.assertEqual(ui.code[3].value, answer)
            self.assertTrue(len(ui.dataframe[0].value))
        ui.toggle[0].set_value(False).run()
        self.assertFalse(ui.code)

    def test_backend_contract(self):
        ssh, backend = Mock(), Mock()
        with patch.dict(sys.modules, {"ssh_client": ssh, "database_llm": backend}):
            ui = AppTest.from_file("../app.py").run()
            ui.text_input[0].input("student")
            ui.text_input[1].input("dummy")
            ui.button[0].click().run()
            ssh.connect.assert_called_once_with("student", "dummy")
            for q in ["Count loans", "Count applications"]:
                backend.ask.return_value = dict(question=q, sql="SELECT 1", table="n\n1", answer="One")
                ui.text_input[0].input(q)
                next(b for b in ui.button if b.label == "Ask").click().run()
                backend.ask.assert_called_with(q, ssh.connect.return_value)
                self.assertEqual(ui.dataframe[0].value.iloc[0, 0], 1)
            next(b for b in ui.button if b.label == "Disconnect").click().run()
            ssh.connect.return_value.close.assert_called_once()
            self.assertFalse(ui.dataframe)
            self.assertFalse(ui.exception)
