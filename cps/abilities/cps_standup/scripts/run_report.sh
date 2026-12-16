#!/usr/bin/env bash
# run_report.sh — run cps_standup.py and print the compact standup findings.
#
# Called by the aiops ability runtime as: bash run_report.sh [arguments]
# Arguments from the agent are ignored on purpose: the report always runs the
# same way, and the agent cannot make the script write files.
set -euo pipefail
cd "$(dirname "$0")"
exec python3 cps_standup.py
