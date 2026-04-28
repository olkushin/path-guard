# path-guard

`path-guard` is a small Bash profile hook for PATH hygiene. It removes duplicate entries while preserving first-seen order, warns when a directory no longer exists, and reads settings from a TOML file.

Clone the repository and source the guard from your profile:

```sh
git clone https://github.com/olkushin/path-guard.git
. ./path_guard.sh
path_guard_refresh
```

Run the shell tests:

```sh
bash tests/test_path_guard.sh
```

Configuration lives in `config.toml`; set `warn_missing = false` to silence missing-directory reports.
