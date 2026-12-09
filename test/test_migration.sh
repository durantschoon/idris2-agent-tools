#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SG_CONFIG="${ROOT_DIR}/sgconfig.yml"
CLI="${ROOT_DIR}/bin/idris2-agent-tools"
CONSTRUCTS="${ROOT_DIR}/test/fixtures/Idris2Constructs.idr"
LITERATE="${ROOT_DIR}/test/fixtures/Literate.lidr"

SG_POLICY=()
if ast-grep --help 2>/dev/null | grep -q -- --custom-languages; then
    SG_POLICY=(--custom-languages allow)
fi

echo "==> Checking Idris2Constructs.idr parses with 0 ERROR nodes..."
ERRORS=$(ast-grep scan ${SG_POLICY[@]+"${SG_POLICY[@]}"} -c "${SG_CONFIG}" \
    --inline-rules $'id: parse-error\nlanguage: idris2\nrule:\n  kind: ERROR' \
    "${CONSTRUCTS}" 2>&1 || true)
if echo "${ERRORS}" | grep -q 'parse-error'; then
    echo "FAILED: Unexpected parse ERROR nodes in ${CONSTRUCTS}:"
    echo "${ERRORS}"
    exit 1
fi

echo "==> Checking all 9 rules fire on Idris2Constructs.idr..."
SCAN_OUT=$("${CLI}" scan "${CONSTRUCTS}" 2>&1)
for rule in \
    find-module-declarations \
    find-import-declarations \
    find-data-declarations \
    find-constructors \
    find-type-signatures \
    find-function-definitions \
    find-case-expressions \
    find-with-declarations \
    find-holes; do
    if ! echo "${SCAN_OUT}" | grep -q "${rule}"; then
        echo "FAILED: Expected rule ${rule} to match in ${CONSTRUCTS}"
        exit 1
    fi
done

echo "==> Checking CLI run -k data and run -k hole..."
"${CLI}" run -k data "${CONSTRUCTS}" | grep -q "MyVect" || { echo "FAILED: run -k data missed MyVect"; exit 1; }
"${CLI}" run -k hole "${CONSTRUCTS}" | grep -q "nonzero_hole" || { echo "FAILED: run -k hole missed nonzero_hole"; exit 1; }

echo "==> Checking bird-track .lidr behavior (known unsupported in kayhide/tree-sitter-idris)..."
# sgconfig.yml intentionally omits .lidr; verify scan skips Literate.lidr cleanly with 0 false hits.
LIDR_SCAN=$("${CLI}" scan "${LITERATE}" 2>&1 || true)
if echo "${LIDR_SCAN}" | grep -q "note\["; then
    echo "FAILED: Expected .lidr to be skipped by sgconfig.yml, but got matches:"
    echo "${LIDR_SCAN}"
    exit 1
fi

echo "All migration checks passed!"
