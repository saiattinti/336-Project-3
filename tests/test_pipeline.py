import unittest
from unittest.mock import patch, Mock
import database_llm as backend

class PipelineTests(unittest.TestCase):
    @patch('database_llm.summarize', return_value='One application.')
    @patch('database_llm.run_select', return_value='n\n1')
    @patch('database_llm.generate_sql', return_value='```sql\nSELECT 1 AS n;\n```')
    def test_pipeline(self, generate, run, summarize):
        connection = Mock()
        result = backend.ask('Count applications', connection)
        run.assert_called_once_with(connection, 'SELECT 1 AS n;')
        summarize.assert_called_once_with('Count applications', 'SELECT 1 AS n;', 'n\n1')
        self.assertEqual(result['answer'], 'One application.')

    @patch('database_llm.run_select')
    @patch('database_llm.generate_sql', return_value='DELETE FROM p2_application;')
    def test_invalid_stops_before_ssh(self, generate, run):
        with self.assertRaises(ValueError):
            backend.ask('Bad query', Mock())
        run.assert_not_called()
