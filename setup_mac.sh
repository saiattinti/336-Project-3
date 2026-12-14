#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
py="${PYTHON:-python3}"
if [[ -z "${PYTHON:-}" ]] && command -v python3.12 >/dev/null; then py=python3.12; fi
"$py" -c 'import sys; assert sys.version_info >= (3,10), "Use Python 3.12 (python.org or Homebrew)"'
"$py" -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install --prefer-binary -r requirements.txt
python -m unittest discover -s tests
if [[ ! -s model.gguf ]]; then
    curl --fail --location --retry 3 --continue-at - --output model.gguf.part \
      https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf
    python -c 'from pathlib import Path; p=Path("model.gguf.part"); assert p.stat().st_size > 1900000000 and p.open("rb").read(4)==b"GGUF", "Invalid model download"'
    mv model.gguf.part model.gguf
fi
python - <<'PY'
from llm import generate_sql
from sql_filter import extract_select
print("Local model check:", extract_select(generate_sql("How many applications are there?")))
PY
