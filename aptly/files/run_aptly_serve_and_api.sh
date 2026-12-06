#!/bin/bash

# Starts the aptly REST API and aptly serve in the same container.
#
# - aptly api serve runs with -no-lock so the database is only locked per
#   request and aptly serve can share it.
# - aptly serve exits right away when there are no published repositories,
#   so it is restarted every APTLY_SERVE_RETRY_INTERVAL seconds.
# - If the API exits, the whole container stops.

set -uo pipefail

APTLY_CONFIG="${APTLY_CONFIG:-/etc/aptly.conf}"
APTLY_SERVE_LISTEN="${APTLY_SERVE_LISTEN:-:8080}"
APTLY_API_LISTEN="${APTLY_API_LISTEN:-:8081}"
APTLY_SERVE_RETRY_INTERVAL="${APTLY_SERVE_RETRY_INTERVAL:-10}"

if [ ! -r "${APTLY_CONFIG}" ]; then
    echo "ERROR: aptly config file ${APTLY_CONFIG} is not readable" >&2
    exit 1
fi

run_serve_loop() {
    local child=""
    trap '[ -n "${child}" ] && kill -TERM "${child}" 2>/dev/null; exit 0' TERM INT

    while true; do
        echo "INFO: Starting aptly serve on ${APTLY_SERVE_LISTEN}"
        aptly serve -config="${APTLY_CONFIG}" -listen="${APTLY_SERVE_LISTEN}" &
        child=$!
        wait "${child}"
        echo "WARNING: aptly serve exited with status $?, retrying in ${APTLY_SERVE_RETRY_INTERVAL}s" >&2
        sleep "${APTLY_SERVE_RETRY_INTERVAL}" &
        child=$!
        wait "${child}"
    done
}

echo "INFO: Starting aptly api serve on ${APTLY_API_LISTEN}"
aptly api serve -config="${APTLY_CONFIG}" -no-lock -listen="${APTLY_API_LISTEN}" &
api_pid=$!

run_serve_loop &
serve_pid=$!

stopping=0
shutdown() {
    kill -TERM "${api_pid}" "${serve_pid}" 2>/dev/null || true
}
trap 'stopping=1; shutdown' TERM INT

# The serve loop never ends by itself, so this returns when the API exits
# or when a signal is received.
wait -n "${api_pid}" "${serve_pid}"
status=$?

shutdown
wait

# A requested stop (docker stop) is a clean exit; otherwise the API died.
if [ "${stopping}" -eq 1 ]; then
    echo "INFO: aptly stopped"
    exit 0
fi
echo "ERROR: aptly api serve exited with status ${status}" >&2
exit "${status}"
