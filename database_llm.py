"""Shared query pipeline and interactive CLI."""
from getpass import getpass
from llm import generate_sql, summarize
from sql_filter import extract_select
from ssh_client import connect, run_select

def ask(question, connection):
    sql = extract_select(generate_sql(question))
    table = run_select(connection, sql)
    answer = summarize(question, sql, table)
    return dict(question=question, sql=sql, table=table, answer=answer)

def main():
    connection = None
    try:
        connection = connect(input('iLab username: ').strip(), getpass('iLab password: '))
        while True:
            question = input('Question (exit to quit): ')
            if question == 'exit':
                break
            if not question.strip():
                continue
            try:
                result = ask(question, connection)
                print('\nSQL:', result['sql'], '\n' + result['table'], '\nAnswer:', result['answer'])
            except Exception as exc:
                print('Query failed:', exc)
    except (EOFError, KeyboardInterrupt):
        pass
    except Exception as exc:
        print('Connection failed:', exc)
    finally:
        if connection is not None:
            connection.close()

if __name__ == '__main__':
    main()
