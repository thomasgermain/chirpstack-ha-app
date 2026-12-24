#!/usr/bin/env bash
# Run by the Supervisor before a backup (backup_pre in config.yaml).
# Makes a consistent copy of the database while ChirpStack is running.
# run.sh uses this copy after a restore. If this script fails, the
# Supervisor reports the backup as failed.
set -euo pipefail

readonly DB=/data/chirpstack.sqlite
readonly COPY=/data/backup.sqlite

rm -f "${COPY}"
# The database does not exist yet during the very first start.
[[ -f "${DB}" ]] || exit 0
sqlite3 -bail -cmd ".timeout 10000" "${DB}" "VACUUM INTO '${COPY}'"
