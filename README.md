# CS 336 Project 3 | NJ Mortgage Explorer

The local Qwen model translates a question into one PostgreSQL SELECT. The Mac validates the query and sends it over SSH to iLab. The remote script validates it again and uses a read-only database session. The same local model then explains the returned table.

## Team contributions

| Member | Contribution |
| --- | --- |
| Nico Arroyo | Database setup, original iLab query script and initial SQL prompt |
| Edwin Chau | Local model integration, SSH, command-line loop and pipeline tests |
| Sai Attinti | SQL extraction, Streamlit UI, offline examples, tests and integration coordination |
| Suraj Patel | Integration branch, schema-specific prompts, iLab output and host key changes, initial live testing |

The main integration challenge was keeping the model's schema, the database and the displayed columns consistent. An interesting example is denial reasons. Each application can have multiple recorded reasons, so counting reasons can produce a different answer from counting distinct applications.

All three extra-credit features are implemented in the Streamlit app. These include repeated live questions with summaries, sortable tables and a debug toggle for the original question, SQL, result and answer. Check the final live setup before recording.

## Quick start from Mac Terminal

Use Python 3.12, Git, the macOS command line tools and a Rutgers iLab account with authorized access to database `sa2078`, schema `hmda_test`. The first model download is about 2.1 GB. Start from a new folder to preserve other checkouts.

```bash
cd ~
git clone https://github.com/saiattinti/336-Project-3.git cs336-live
cd cs336-live
bash setup_mac.sh
```

The script creates a virtual environment, installs [local dependencies](requirements.txt), runs tests, downloads the [Qwen2.5 3B Instruct Q4_K_M model](https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/blob/main/qwen2.5-3b-instruct-q4_k_m.gguf) and prints a sample generated SELECT. This step makes no database connection. The model uses llama-cpp-python, ChatML, an 8192-token context and CPU by default. If a compiler is missing, run `xcode-select --install`, finish the installation and retry. Set `PYTHON=python3.12` if needed. With a working GGUF already downloaded, put it at `model.gguf` before setup.

### Check iLab and install the remote script

Run from the same Mac folder. Replace YOUR_NETID with your own login. Verify any new host fingerprint through Rutgers before accepting it. Enter passwords only into the terminal prompt. Several prompts are normal.

```bash
bash setup_ilab.sh YOUR_NETID
```

This script checks the existing table over SSH, copies three files into the dedicated remote folder `~/cs336-p3` (replacing prior copies there), creates its Python environment and runs the count through the script. There is no database rebuild. Both counts should equal **349563**. The script uses the signed-in user's PostgreSQL role. iLab must already allow that role to authenticate noninteractively for the remote Python call.

For a manual check, SSH into iLab and run these commands after setup.

```bash
cd ~/cs336-p3
psql -X -h postgres.cs.rutgers.edu -d sa2078 -c 'SELECT COUNT(*) FROM hmda_test.p2_application;'
.venv/bin/python ilab_script.py "SELECT COUNT(*) FROM hmda_test.p2_application;"
exit
```

If access fails, confirm your own role, database and schema with the database owner. Do not borrow passwords or run import scripts to fix permissions. For a connection error, verify normal SSH access first. A fixed authorized host can be selected with `export ILAB_HOST=ilab1.cs.rutgers.edu` before both setup and launch. See [Rutgers iLab access](https://resources.cs.rutgers.edu/docs/instructional-lab/). The optional system known-hosts file is used only if present. For custom installations, set ILAB_SCRIPT and ILAB_PYTHON to the remote paths. Remote PostgreSQL settings use PGHOST, PGPORT, PGDATABASE and PGUSER if set in the remote process.

### Run the live application on your Mac

```bash
cd ~/cs336-live
source .venv/bin/activate
python database_llm.py
```

Enter the same iLab username and password. Try the [five checks](tests/questions.md). Type exactly `exit` to disconnect, then launch the UI from that terminal.

```bash
python -m streamlit run app.py
```

Choose **Live database**, connect, ask a question and click **Ask**. Sort the loan-type results by clicking a column heading. Turn on **Debug view** to inspect all four fields. Enter a new question to repeat. Disconnect when done. Offline examples use fixed answers and do not qualify for the recording.

### Rebuild only for a separate empty database

Use the [team's Project 2 scripts](https://github.com/milesbobcat-alt/336-Project-2) under sql/. The old project1.sql and prompt.txt use a different schema and are retained for reference. The following optional steps assume a fresh database you control. Set PGDATABASE to its name and PGHOST to its host before running. The scripts drop tables. Never run them against an existing class database. Run from the repo root.

```bash
(
set -e
: "${PGDATABASE:?Choose an empty database first}"
cd sql
unzip -n ../data/HMDA-2017-NJ.zip -d ../data
psql -X -v ON_ERROR_STOP=1 -c 'CREATE SCHEMA hmda_test; SET search_path=hmda_test;' \
    -f preliminary_upload.sql -f normalize_hmda_project2.sql -f part3.sql
)
```

The CSV is the bundled 2017 New Jersey HMDA data. The final normalized schema and representative rows are in [the SQL prompt](prompts/sql.txt). [The summary template](prompts/answer.txt) receives the question, query and results.

## Verification and submission

Run `python -m unittest discover -s tests -v` in the Mac environment. Tests simulate SSH and model responses. They cannot establish live accuracy. Use [the checklist](EXECUTION.md) for outstanding steps. Record at least three distinct successful live queries and put an accessible link in [demo_link.txt](demo_link.txt).

ChatGPT assisted with planning, code generation (including the SQL filter, frontend, tests and integration), debugging and documentation. Include complete chat transcripts from every contributor in the private course submission. Keep credentials, transcripts and model weights out of the public repository.
