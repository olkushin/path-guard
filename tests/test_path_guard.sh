#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../path_guard.sh
. "$ROOT/path_guard.sh"

failures=0

assert_equal() {
    local expected="$1"
    local actual="$2"
    local label="$3"
    if [ "$expected" = "$actual" ]; then
        echo "ok - $label"
    else
        echo "not ok - $label" >&2
        echo "expected: $expected" >&2
        echo "actual:   $actual" >&2
        failures=$((failures + 1))
    fi
}

result="$(path_guard_dedupe "/usr/bin:/bin:/usr/bin:/usr/local/bin")"
assert_equal "/usr/bin:/bin:/usr/local/bin" "$result" "dedupe preserves first-seen order"

result="$(path_guard_dedupe ":/a::/b:")"
assert_equal "/a:/b" "$result" "empty entries are skipped"

tmpdir="$(mktemp -d)"
mkdir -p "$tmpdir/present"
warnings="$(path_guard_missing "$tmpdir/present:$tmpdir/missing" 2>&1 >/dev/null)"
case "$warnings" in
    *"missing directory: $tmpdir/missing"*)
        echo "ok - missing directories are reported"
        ;;
    *)
        echo "not ok - missing directories are reported" >&2
        failures=$((failures + 1))
        ;;
esac

config="$tmpdir/config.toml"
cat > "$config" <<'TOML'
[path_guard]
warn_missing = false
quiet = true
TOML
PATH_GUARD_WARN_MISSING=1
PATH_GUARD_QUIET=0
path_guard_parse_config "$config"
assert_equal "0" "$PATH_GUARD_WARN_MISSING" "config disables missing warnings"
assert_equal "1" "$PATH_GUARD_QUIET" "config enables quiet mode"

original_path="$PATH"
PATH="/a:$tmpdir/present:/a"
PATH_GUARD_CONFIG="$tmpdir/absent.toml"
PATH_GUARD_WARN_MISSING=0
PATH_GUARD_QUIET=0
path_guard_refresh
assert_equal "/a:$tmpdir/present" "$PATH" "refresh deduplicates PATH"
PATH="$original_path"

rm -rf "$tmpdir"

if [ "$failures" -ne 0 ]; then
    echo "$failures test(s) failed" >&2
    exit 1
fi

echo "all tests passed"
