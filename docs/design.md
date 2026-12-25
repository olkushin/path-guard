# PATH Guard design notes

## Problem

Login profiles accumulate PATH entries from package managers, version managers, and local tool directories. Repeated entries make diagnostics noisy; stale directories make command lookup unpredictable. PATH Guard applies a small, deterministic cleanup pass at profile load time.

## Invariants

1. First occurrence wins. The relative order of unique entries is preserved.
2. Empty entries are discarded rather than treated as the current directory.
3. Missing directories are reported to standard error, but are not removed from PATH.
4. Configuration is read from a TOML file when present; absent configuration leaves defaults in force.
5. Refreshing PATH is idempotent: applying the guard twice produces the same PATH string.

## Configuration

The `[path_guard]` table accepts two booleans:

- `warn_missing`: report directories that do not exist.
- `quiet`: suppress missing-directory reports even when `warn_missing` is true.

Values are bare TOML booleans. The reader intentionally handles only flat keys in the `[path_guard]` table; nested TOML tables are ignored.

## Failure modes

A missing configuration file is ignored. Malformed lines are skipped. Unknown keys are ignored. The guard does not create directories, download tools, or rewrite profile files.

## Test strategy

The shell tests source `path_guard.sh` and exercise pure helpers for deduplication, missing-directory reporting, configuration parsing, and refresh behaviour. Tests use temporary directories and restore the original PATH before exit.
