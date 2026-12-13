"""Extract one PostgreSQL query. The remote role must still be read-only."""
import json
import re

from pglast.parser import ParseError, parse_sql_json

FUNCTIONS = set("""
    count sum avg min max round trunc abs floor ceil ceiling sqrt power
    lower upper length trim btrim substring concat concat_ws replace
    string_agg array_agg bool_and bool_or stddev variance percentile_cont
    percentile_disc rank dense_rank row_number lag lead date_part date_trunc
""".split())


def _check(node):
    if isinstance(node, list):
        for child in node:
            _check(child)
    elif isinstance(node, dict):
        for key, value in node.items():
            if key.endswith("Stmt") and key != "SelectStmt":
                raise ValueError("Only SELECT queries are supported.")
            if key in {"intoClause", "lockingClause"}:
                raise ValueError("Creating tables and locking rows are unsupported.")
            if key == "FuncCall":
                name = [part["String"]["sval"] for part in value["funcname"]]
                if name[-1] not in FUNCTIONS or name[:-1] not in ([], ["pg_catalog"]):
                    raise ValueError("Unsupported SQL function.")
            _check(value)


def extract_select(raw: str) -> str:
    """Accept bare SQL, a labeled answer or one fenced SQL block."""
    if not isinstance(raw, str) or not raw.strip() or "\x00" in raw:
        raise ValueError("Expected nonempty SQL text.")
    sql = raw.strip()
    sql = re.sub(r"(?i)^here(?:'s| is) (?:the |your )?(?:sql )?query:\s*", "", sql)
    if "```" in sql:
        parts = sql.split("```")
        if len(parts) != 3 or re.search(
            r"\b(select|with|insert|update|delete|drop|alter|create|copy|call|truncate)\b|;",
            parts[0] + " " + parts[2], re.I
        ):
            raise ValueError("Expected one unambiguous SQL block.")
        sql = re.sub(r"^\s*(?:sql|postgresql|postgres|pgsql)\b", "", parts[1], flags=re.I).strip()
    sql = re.sub(r"^(?:(?:here(?:'s| is) (?:the |your )?)?(?:sql(?: query)?|query|answer)):\s*",
                 "", sql, flags=re.I)
    try:
        statements = json.loads(parse_sql_json(sql))["stmts"]
        if len(statements) != 1 or "SelectStmt" not in statements[0]["stmt"]:
            raise ValueError("Expected exactly one SELECT query.")
        root = statements[0]["stmt"]["SelectStmt"]
        if "valuesLists" in root or not re.match(r"(?i)^(select|with)\b", sql):
            raise ValueError("Start the query with SELECT or WITH.")
        _check(statements[0]["stmt"])
    except (ParseError, RecursionError) as exc:
        raise ValueError("Could not parse a single PostgreSQL SELECT.") from exc
    return sql
