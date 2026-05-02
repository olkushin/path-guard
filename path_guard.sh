#!/usr/bin/env bash
# PATH Guard: deduplicate PATH entries and report missing directories.

set -u

PATH_GUARD_SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PATH_GUARD_CONFIG=${PATH_GUARD_CONFIG:-$PATH_GUARD_SCRIPT_DIR/config.toml}
PATH_GUARD_WARN_MISSING=1
PATH_GUARD_QUIET=0

path_guard_trim() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

path_guard_parse_config() {
    local file="$1"
    local line key value section=""
    [ -r "$file" ] || return 0
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%%#*}"
        line="$(path_guard_trim "$line")"
        [ -n "$line" ] || continue
        case "$line" in
            "["*"]]")
                section="${line#?}"
                section="${section%?}"
                continue
                ;;
        esac
        case "$line" in
            *=*) ;;
            *) continue ;;
        esac
        key="$(path_guard_trim "${line%%=*}")"
        value="$(path_guard_trim "${line#*=}")"
        case "$section.$key" in
            path_guard.warn_missing)
                case "$value" in
                    true|1|yes) PATH_GUARD_WARN_MISSING=1 ;;
                    false|0|no) PATH_GUARD_WARN_MISSING=0 ;;
                esac
                ;;
            path_guard.quiet)
                case "$value" in
                    true|1|yes) PATH_GUARD_QUIET=1 ;;
                    false|0|no) PATH_GUARD_QUIET=0 ;;
                esac
                ;;
        esac
    done < "$file"
}

path_guard_dedupe() {
    local input="${1-}"
    local entry
    local output=""
    local -A seen=()
    local IFS=:
    for entry in $input; do
        [ -n "$entry" ] || continue
        if [ "${seen[$entry]-}" = "1" ]; then
            continue
        fi
        seen["$entry"]=1
        if [ -z "$output" ]; then
            output="$entry"
        else
            output="$output:$entry"
        fi
    done
    printf '%s' "$output"
}

path_guard_missing() {
    local input="${1-}"
    local entry
    local IFS=:
    for entry in $input; do
        [ -n "$entry" ] || continue
        if [ ! -d "$entry" ]; then
            echo "path-guard: missing directory: $entry" >&2
        fi
    done
}

path_guard_refresh() {
    local original="${PATH-}"
    local deduped
    path_guard_parse_config "$PATH_GUARD_CONFIG"
    deduped="$(path_guard_dedupe "$original")"
    if [ "$PATH_GUARD_WARN_MISSING" -eq 1 ] && [ "$PATH_GUARD_QUIET" -eq 0 ]; then
        path_guard_missing "$deduped"
    fi
    PATH="$deduped"
    export PATH
}

path_guard_usage() {
    cat <<'USAGE'
Usage: path_guard.sh [--config FILE] [--quiet] [--check]

Deduplicate PATH entries and warn about missing directories.
USAGE
}

path_guard_main() {
    local check=0
    local entry
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --config)
                if [ "$#" -lt 2 ]; then
                    echo "path-guard: --config needs a file" >&2
                    return 2
                fi
                PATH_GUARD_CONFIG="$2"
                shift 2
                ;;
            --quiet)
                PATH_GUARD_QUIET=1
                shift
                ;;
            --check)
                check=1
                shift
                ;;
            -h|--help)
                path_guard_usage
                return 0
                ;;
            *)
                echo "path-guard: unknown option: $1" >&2
                return 2
                ;;
        esac
    done
    path_guard_refresh
    if [ "$check" -eq 1 ]; then
        local IFS=:
        for entry in ${PATH-}; do
            [ -n "$entry" ] || continue
            [ -d "$entry" ] || return 1
        done
    fi
    return 0
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    path_guard_main "$@"
fi
