# CS 336 Project 3 | Contributions and execution

| Part | Contributor | Responsibilities |
| --- | --- | --- |
| 1 | Nico Arroyo | Database setup, iLab query script and initial SQL prompt |
| 2 | Edwin Chau | Local model integration, SSH, command-line program and pipeline tests |
| 3 | Sai Attinti | SQL extraction, Streamlit frontend, offline examples and tests |
| 4 | Suraj Patel | iLab integration, prompt adaptation and initial live testing |

## Part 1 — Nico Arroyo

- [project1.sql](project1.sql) defines the database setup for Nico’s original schema. This file and the original prompt are retained for attribution only.
- [ilab_script.py](ilab_script.py) accepts a query as its first argument, runs it in a read-only PostgreSQL session and prints a pipe-delimited table.
- [prompt.txt](prompt.txt) provides the initial SQL generation instructions and schema.

## Part 2 — Edwin Chau

- [llm.py](llm.py) loads a local GGUF model on demand and reuses it to generate SQL and summarize results. Edwin targeted Qwen2.5 3B Instruct.
- [ssh_client.py](ssh_client.py) connects to iLab using a verified host key and passes SQL to the remote script.
- [database_llm.py](database_llm.py) handles the interactive loop and provides the shared `ask(question, connection)` function used by the frontend.
- [test_pipeline.py](tests/test_pipeline.py) checks the query flow and verifies that invalid SQL stops before SSH. It uses simulated model and database responses.
- [requirements.txt](requirements.txt) includes the model and SSH dependencies alongside the existing frontend and parser packages.

## Part 3 — Sai Attinti

- [sql_filter.py](sql_filter.py) extracts one PostgreSQL SELECT and checks it before SSH.
- [app.py](app.py) provides the Streamlit interface with masked login, repeat questions, sortable results, summaries and a debug view showing the question, SQL, raw output and answer.
- [examples.py](examples.py) provides offline examples. [test_app.py](tests/test_app.py) and [test_sql_filter.py](tests/test_sql_filter.py) cover the interface and SQL checks.

## Part 4 — Suraj Patel

Suraj’s [integration branch](https://github.com/saiattinti/336-Project-3/pull/1) introduced the hmda_test queries, iLab dependencies, server-side validation, pipe-delimited results and shared host key support. He reported one successful count in his original environment. Sai is taking over final testing.

## Final handoff

Use the [README](README.md) for the current setup and [five questions](tests/questions.md) for checks.

- [x] Combine the branches, adapt the final schema prompt and add example INSERTs.
- [x] Make the iLab role follow the signed-in user and make the shared key file optional.
- [x] Test the local interface and pipeline with simulated services.
- [ ] Confirm the actual iLab count and local GGUF generation on the presenting Mac.
- [ ] Verify three or more live questions end to end, including the sortable table and debug view.
- [ ] Record three successful queries and replace the placeholder in demo_link.txt.
- [ ] Confirm the team credits, extra credit and install steps, and collect everyone's complete AI transcripts privately.
