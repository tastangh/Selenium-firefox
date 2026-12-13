#!/usr/bin/env bash
set -euo pipefail

TEST_DIR="${TEST_DIR:-/app/tests/robot}"
RESULTS_DIR="${RESULTS_DIR:-/app/results}"
XVFB_GEOMETRY="${XVFB_GEOMETRY:-1280x1024x24}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUT_DIR="${RESULTS_DIR}/${TIMESTAMP}"

if [[ ! -d "${TEST_DIR}" ]]; then
    echo "ERROR: TEST_DIR does not exist: ${TEST_DIR}" >&2
    exit 1
fi

mkdir -p "${OUT_DIR}"

echo "[selenium-firefox] Running Robot Framework suite in ${TEST_DIR}"
echo "[selenium-firefox] Virtual display geometry: ${XVFB_GEOMETRY}"
echo "[selenium-firefox] Output directory: ${OUT_DIR}"

exec xvfb-run \
    --auto-servernum \
    --server-args="-screen 0 ${XVFB_GEOMETRY}" \
    robot --outputdir "${OUT_DIR}" "$@" "${TEST_DIR}"
