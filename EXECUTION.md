# CS 336 Project 3 | Execution plan

Part 4 runs locally with offline examples. Live queries require Parts 1–3.

## Claim one part

Pick any open part. Edit this file on GitHub, replace **Open** in just that row with your name or GitHub handle, and commit the change. Check the latest table before saving so two people don’t claim the same part.

| Part | Work | Target share | Claimed by |
| --- | --- | --- | --- |
| 1 | Database and iLab script supplied, verification pending | 25% | Nico Arroyo |
| 2 | Local model, prompt integration and demo (initial prompt supplied) | 25% | Open |
| 3 | SSH, command line and backend integration | 25% | Open |
| 4 | SQL extraction, automated tests and extra-credit UI | 25% | Sai Attinti |

## Contributions for review

Nico Arroyo supplied [ilab_script.py](ilab_script.py) and [project1.sql](project1.sql) for Part 1 and the initial [prompt.txt](prompt.txt) for Part 2. Part 2 remains open for model integration, prompt testing and the demo.

Before live testing, confirm which schema is deployed. Nico’s prompt uses `Application`, while the existing scripts in `sql/` use `p2_application`. Keep the prompt aligned with the deployed schema. Review the database account settings and agree on a table format with Part 4. The iLab script prints space-aligned columns and the frontend expects pipe separators. Test on iLab before marking Part 1 complete.

## Responsibilities

Each person owns one component, tests it independently, and verifies another person's work. Everyone supplies their own README notes, dependency versions, citations and complete AI transcripts. Pair up on setup problems before spending time on presentation.

### Part 1 — PostgreSQL and iLab

**Nico Arroyo supplied** [project1.sql](project1.sql) for database setup and [ilab_script.py](ilab_script.py) to run a query in a read-only session and print the results. Live testing is unverified.

**Remaining work for Nico**

- Confirm the deployed schema with Part 2. Compare Nico’s setup with the [Project 2](https://github.com/milesbobcat-alt/336-Project-2) scripts in `sql/`. Document which setup to use, credit the source and share final table definitions and sample rows. Avoid running both setup paths.
- Finish the existing script. Configure the database account per user, handle connection failures safely, enforce a single SELECT and return a readable pipe-separated table for Part 4. Record the PostgreSQL driver and pandas dependencies in `requirements-ilab.txt`.
- Test a count, a join, empty results and rejection of multiple statements on iLab. Record at least three questions and verified answers in `tests/questions.md`. Compare Part 3’s remote results with direct psql output once connected.

### Part 2 — Local model and prompts

**Nico Arroyo supplied** [prompt.txt](prompt.txt), the initial natural-language-to-SQL prompt. The remaining Part 2 work is open to claim.

**Remaining work for whoever claims Part 2**

- Implement `llm.py`. Load one local model of at most 4B parameters once per session. Document the exact model, download, context size and runtime in the README. Keep weights outside Git.
- Adapt Nico’s `prompt.txt` into `prompts/sql.txt` after Part 1 confirms the deployed schema. Check table names, columns, joins and representative INSERTs. Test that the model returns a single PostgreSQL SELECT without commentary.
- Expose `generate_sql(question) -> str` for raw model output and `summarize(question, sql, table) -> str`. The latter fills `prompts/answer.txt` with all three inputs and uses the same model. Require answers grounded in the returned rows. Test both prompts on fixed tables and review Part 4's summaries for accuracy.
- Coordinate the three-query demo recording and put the accessible video link in `demo_link.txt`.

### Part 3 — SSH and command line

- Implement `ssh_client.py` with Paramiko. Verify the host key, prompt with getpass for passwords and reuse the connection. Expose `run_select(connection, sql) -> str`. Pass SQL as one safely quoted argument to the remote Python script. Handle timeouts, stderr and disconnects.
- In `database_llm.py`, expose `ask(question, connection)` returning a dictionary with keys `question`, `sql`, `table`, `answer`. Call generate_sql → extract_select → run_select → summarize. Print the table and answer. Report failures without inventing results. Repeat until the exact input `exit` and close the connection. Guard CLI startup so imports never launch a loop.
- Collect local dependencies from the team in `requirements.txt`. Test with a fake table first, then verify Part 1's script over SSH.

### Part 4 — SQL extraction, interface and validation

Implemented and tested locally with Python 3.12. From the repository root, use a virtual environment and run

```bash
python -m pip install -r requirements.txt
python -m unittest discover -s tests
python -m streamlit run app.py
```

Choose **Offline examples** in the sidebar, pick a question and click **Show example**. Sort by clicking a column header. Switch on **Debug view** to inspect each field. `examples.py` contains three fixed CSV summaries for local UI tests only. These examples do not qualify for the live demo.

**Integration for Parts 1–3**

- Part 1 should return a header and pipe-delimited rows, or a single column with a header. The remote script must enforce read-only access independently of this filter.
- Part 2 should request one bare SELECT or WITH … SELECT, optionally in a SQL fence. Avoid extra prose and unsupported functions. The filter uses pglast's PostgreSQL parser.
- Part 3 should expose `ssh_client.connect(username, password)` returning a connection with `.close()`. Keep CLI getpass prompts separate. In `database_llm.ask(question, connection)`, call `extract_select(raw)` before SSH and stop on ValueError. Return the four fields above. Append dependencies to requirements.txt.
- Parts 1 and 3 should verify **Live database** against iLab after integrating the model. Local tests in `tests/test_app.py` simulate this connection. Confirm three new questions work before recording.

**Scope**

- Implement `sql_filter.py` with `extract_select(raw) -> str`. Strip Markdown and surrounding prose, parse exactly one read-only SELECT and reject ambiguous or modifying output before SSH. Cover fenced SQL, quoted semicolons, extra statements and invalid output in `tests/test_sql_filter.py`. Check Part 2's raw responses.
- For the three optional points, build `app.py` in Streamlit using the shared ask function. Provide repeated questions, masked authentication, a summary box and a sortable table. Agree on a parseable table format with the person handling Part 1, such as aligned pipe-delimited columns. Add a debug toggle with separate panels for question, SQL, raw results and answer.

## Run order after implementation

### 1. Database and iLab | Part 1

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

On iLab, from the directory containing the remote script and requirements file, run

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-ilab.txt
python ilab_script.py "SELECT COUNT(*) FROM p2_application;"
```

Send the person handling Part 3 the absolute paths to the remote virtual environment's Python and the script. SSH commands should use both paths.

### 2. Local machine | All members

From the repository root, install the local dependencies, configure the chosen model path and iLab host as documented in the finished README, then run

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m unittest discover -s tests
python database_llm.py
```

Enter SSH credentials interactively. Ask several questions and type `exit` to finish. For the optional UI run `python -m streamlit run app.py` in the same local environment. The other Python modules are imported. The prompt files are read as text and never executed.

## Acceptance and submission

The grader requires at least three successes on five queries. Compare each answer to direct SQL. Start with these cases.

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
