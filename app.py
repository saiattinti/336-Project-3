"""Run locally with python -m streamlit run app.py."""
import csv
import io
import re

import pandas as pd
import streamlit as st

from examples import EXAMPLES
from sql_filter import extract_select


def table_frame(table):
    """Handle aligned psql output, Markdown tables and plain pipe rows."""
    if isinstance(table, pd.DataFrame):
        return table
    if not isinstance(table, str):
        return pd.DataFrame(table)
    rows = []
    for fields in csv.reader(io.StringIO(table), delimiter="|", skipinitialspace=True):
        if not fields:
            continue
        if len(fields) == 1 and re.fullmatch(r"\(\d+ rows?\)|[-+: ]+", fields[0].strip()):
            continue
        if len(fields) > 2 and not fields[0] and not fields[-1] and (
                not rows or len(fields) == len(rows[0]) + 2):
            fields = fields[1:-1]
        rows.append([value.strip() for value in fields])
    if not rows:
        return pd.DataFrame()
    if any(len(row) != len(rows[0]) for row in rows):
        raise ValueError("Uneven rows")
    frame = pd.DataFrame(rows[1:], columns=rows[0])
    if not frame.columns.is_unique:
        raise ValueError("Duplicate columns")
    for name in frame:
        values = frame[name].replace({"NULL": None, "": None})
        if values.notna().any() and not values.str.match(r"^0\d", na=False).any():
            try:
                frame[name] = pd.to_numeric(values)
            except ValueError:
                pass
    return frame


def render(result, offline, debug):
    with st.container(border=True):
        st.caption("EXAMPLE ANSWER" if offline else "MODEL ANSWER")
        st.text(result["answer"])
    st.subheader("Query results")
    try:
        frame = table_frame(result["table"])
    except (ValueError, csv.Error):
        st.warning("Could not separate columns. Showing the original output.")
        st.code(str(result["table"]), language=None)
    else:
        if frame.empty:
            st.info("No matching rows.")
        else:
            st.caption(f"{len(frame):,} rows returned · Click a column heading to sort")
            st.dataframe(frame, hide_index=True, width="stretch")
    if debug:
        st.subheader("Debug view")
        for title, key in [("Original question", "question"), ("SQL query", "sql"),
                           ("Raw database output", "table"), ("Answer", "answer")]:
            with st.container(border=True):
                st.caption(title)
                st.code(str(result[key]), language="sql" if key == "sql" else None)


def disconnect():
    connection = st.session_state.pop("connection", None)
    st.session_state.pop("result", None)
    if connection is not None:
        connection.close()


def main():
    st.set_page_config(page_title="NJ Mortgage Explorer", page_icon="🏠")
    state = st.session_state
    with st.sidebar:
        st.header("Workspace")
        mode = st.radio("Data source", ["Live database", "Offline examples"],
                        on_change=disconnect)
        offline = mode == "Offline examples"
        debug = st.toggle("Debug view")
        if not offline and "connection" in state:
            st.button("Disconnect", on_click=disconnect)
    st.caption("NEW JERSEY   /   HMDA   /   2017")
    st.title("Mortgage explorer")
    if offline:
        st.info("Three saved examples from the CSV. No model or database is running.")
        prompt = st.selectbox("Choose a sample question", list(EXAMPLES))
    else:
        try:
            from database_llm import ask
            from ssh_client import connect
        except ImportError:
            st.info("Live mode needs the Part 2 backend. Choose Offline examples in the sidebar to preview.")
            return
        if "connection" not in state:
            with st.form("login", clear_on_submit=True):
                username = st.text_input("iLab username")
                password = st.text_input("iLab password", type="password")
                login = st.form_submit_button("Connect", type="primary")
            if login:
                try:
                    state.connection = connect(username.strip(), password)
                except Exception:
                    st.error("Connection failed. Check iLab access and try again.")
                else:
                    st.rerun()
            return
        prompt = ""
    with st.form("ask"):
        question = st.text_input("Ask about mortgage applications", value=prompt,
                                 key=mode + prompt, placeholder=next(iter(EXAMPLES)),
                                 disabled=offline)
        run = st.form_submit_button("Show example" if offline else "Ask", type="primary")
    if run:
        state.pop("result", None)
        if not question.strip():
            st.warning("Enter a question first.")
        elif question == "exit":
            disconnect()
            st.rerun()
        else:
            try:
                with st.spinner("Preparing results…"):
                    if offline:
                        sql, table, answer = EXAMPLES[question]
                        result = dict(question=question, sql=extract_select(sql),
                                      table=table, answer=answer)
                    else:
                        result = ask(question.strip(), state.connection)
                    state.result = {k: result[k] for k in ("question", "sql", "table", "answer")}
            except Exception:
                st.error("Query failed. Run the same question in the CLI for details, then reconnect or rephrase.")
    if "result" in state:
        render(state.result, offline, debug)


if __name__ == "__main__":
    main()
