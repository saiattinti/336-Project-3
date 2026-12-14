#!/bin/bash
# Run this from the Mac. No database tables are changed.
set -euo pipefail
cd "$(dirname "$0")"
netid="${1:?Usage: bash setup_ilab.sh YOUR_NETID}"
[[ "$netid" =~ ^[a-zA-Z0-9]+$ ]] || exit 2
remote="$netid@${ILAB_HOST:-ilab.cs.rutgers.edu}"
ssh "$remote" 'set -e; umask 077; mkdir -p ~/cs336-p3; cd ~/cs336-p3; python3 --version; psql -X -h postgres.cs.rutgers.edu -d sa2078 -v ON_ERROR_STOP=1 -c "SELECT COUNT(*) FROM hmda_test.p2_application;"'
scp ilab_script.py sql_filter.py requirements-ilab.txt "$remote:cs336-p3/"
ssh "$remote" 'set -e; cd ~/cs336-p3; python3 -m venv .venv; .venv/bin/python -m pip install -r requirements-ilab.txt; .venv/bin/python ilab_script.py "SELECT COUNT(*) FROM hmda_test.p2_application;"'
