# shellcheck shell=bash
# PATH Guard entry for ~/.profile.
# Source the guard when present; leave login shells unchanged otherwise.

if [ -r "$HOME/.local/share/path-guard/path_guard.sh" ]; then
    # shellcheck source=/dev/null
    . "$HOME/.local/share/path-guard/path_guard.sh"
    path_guard_refresh
fi

# Keep the local bin directory available even when the guard is absent.
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
esac

export PATH
