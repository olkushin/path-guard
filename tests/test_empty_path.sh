#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../path_guard.sh
. "$ROOT/path_guard.sh"

result="$(path_guard_dedupe "::/usr/bin::/usr/bin:")"
if [ "$result" != "/usr/bin" ]; then
    echo "empty entry test failed: $result" >&2
    exit 1
fi

echo "ok - empty entries are skipped"
