# CS 336 Project 3 | Contributions and execution

| Part | Contributor | Responsibilities |
| --- | --- | --- |
| 1 | Nico Arroyo | Database setup, iLab query script and initial SQL prompt |
| 2 | Edwin Chau | Local model integration, SSH, command-line program and pipeline tests |
| 3 | Sai Attinti | SQL extraction, Streamlit frontend, offline examples and tests |
| 4 | Suraj Patel | Remaining integration, prompts, live testing, demo and submission preparation (pending) |

## Part 1 — Nico Arroyo

- [project1.sql](project1.sql) defines the database setup for Nico’s schema.
- [ilab_script.py](ilab_script.py) accepts a query as its first argument, runs it in a read-only PostgreSQL session and prints the result with pandas.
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

Suraj owns the remaining work through submission preparation. Check off each item once verified. Each teammate should send Suraj their own contribution notes, citations and complete AI chat transcripts privately.

- [ ] Confirm the deployed schema. Nico’s prompt uses `Application` while the [Project 2](https://github.com/milesbobcat-alt/336-Project-2) scripts in `sql/` use `p2_application`. Adapt `prompt.txt` into `prompts/sql.txt` with the verified definitions and sample inserts.
- [ ] Fill `prompts/answer.txt` with instructions to answer from the returned rows, including the literal placeholders `{question}`, `{sql}` and `{table}`. Both prompt files were empty at integration.
- [ ] Configure the iLab account and dependencies, handle connection failures safely and enforce a single SELECT on the server. Align the current space-separated output with the frontend’s pipe-separated format.
- [ ] Test the model (at most 4B parameters), SSH, CLI and frontend together. Compare live answers with direct SQL in `tests/questions.md`. Verify empty results, errors and repeated questions.
- [ ] Replace the placeholder in [demo_link.txt](demo_link.txt) with the actual recording link. Complete the submission checklist below.

### Run order

#### Database and iLab setup

These commands assume the `p2_*` schema. If the team uses Nico’s `Application` schema instead, update the queries and prompts accordingly. Do not run both setup paths on the same database.

Use the working Project 2 database if populated. Verify with `psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -c 'SELECT count(*) FROM p2_application;'` after setting DB_NAME to the actual database name.

Only for a fresh rebuild, use a separate empty database. The original scripts drop tables. From the repository root on the machine running psql, extract the included ZIP once and stay in `sql/` for the import. The extracted CSV is ignored by Git. `unzip -n` preserves any existing CSV.

```bash
cd sql
unzip -n ../data/HMDA-2017-NJ.zip -d ../data
```

Run each command against the same fresh database and inspect each result before proceeding.

```bash
psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -f preliminary_upload.sql
psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -f normalize_hmda_project2.sql
psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -f part3.sql
psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -f part4_checks.sql
psql -h postgres.cs.rutgers.edu -d "$DB_NAME" -f part4_export.sql
```

The first three load the CSV, normalize lookups and create child tables. The fourth checks constraints. The fifth is an optional reconstruction check that writes a CSV. Never run these on each question.

After listing pandas and psycopg2 in `requirements-ilab.txt` and checking the database account in `ilab_script.py`, start on iLab. From the directory containing the remote script and requirements file, run

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-ilab.txt
python ilab_script.py "SELECT COUNT(*) FROM p2_application;"
```

Use the absolute paths to the remote virtual environment’s Python and the script when configuring SSH below.

#### Local testing and live setup

For local testing, run these commands from the repository root.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m unittest discover -s tests
python -m streamlit run app.py
```

Select **Offline examples** to try the three CSV examples. Click a column heading to sort and turn on **Debug view** to inspect all four fields. These examples do not qualify for the live demo.

For live testing, finish the prompts and confirm the iLab host key in your SSH known hosts. In the activated environment, replace the example paths below with the actual paths. Set `ILAB_HOST` if the host differs from `ilab.cs.rutgers.edu`.

```bash
export MODEL_PATH="/local/path/to/model.gguf"
export ILAB_PYTHON="/remote/path/to/.venv/bin/python"
export ILAB_SCRIPT="/remote/path/to/ilab_script.py"
python database_llm.py
```

Enter SSH credentials interactively. Ask several questions and type `exit` to finish. For the optional UI run `python -m streamlit run app.py` in the same local environment. The other Python modules are imported. The prompt files are read as text and never executed.

### Acceptance and submission

The grader requires at least three successes on five queries. Compare each answer to direct SQL. These checks assume the Project 2 table names.

| Question | What to check |
| --- | --- |
| How many mortgages exceed applicant income? | Compare loan_amount_000s with applicant_income_000s on p2_application. Both use thousands. |
| What is the average income for owner-occupied applications? | Verify the owner label in p2_owner_occupancy and state the units. |
| What is the most common denial reason? | Count rows in p2_application_denial by reason and join p2_denial_reason for the label. |
| How many applications are there? | Match the iLab count without child joins. |
| How many applications are there per loan type? | Check the grouped counts sum to the total, including unknowns. |

- Record at least three different successful questions with tables and answers. Verify the video link from another account.
- Finish README.md with names, actual contributions, challenges, interesting findings, extra credit attempted, sources, package installation, configuration and tested run commands.
- Include both required scripts, supporting modules, database scripts, prompts, dependencies, README and demo link. Include **every AI chat transcript**, including this planning chat, in the private course submission. This repo is public. Keep exports outside the working tree and replace the empty transcripts/.gitkeep placeholder in the private submission copy with the full transcripts. Never enter secrets into chats or commit credentials.
