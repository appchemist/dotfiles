#!/bin/bash
# claude-tmux.sh - Launch Claude Code inside tmux for agent team support
# =============================================================================
# Usage:
#   claude-tmux [session-name] [working-directory]
#
# Examples:
#   claude-tmux                     # Default session "claude", current dir
#   claude-tmux my-project          # Named session, current dir
#   claude-tmux my-project ~/code   # Named session, specific dir
# =============================================================================

set -e

usage() {
    echo "Usage: $(basename "$0") [session-name] [working-directory]"
    echo ""
    echo "  Launch Claude Code inside a tmux session."
    echo "  session-name defaults to 'claude'."
    echo "  working-directory defaults to the current directory."
}

case "${1:-}" in
    -h|--help)
        usage
        exit 0
        ;;
esac

if [ $# -gt 2 ]; then
    usage >&2
    exit 1
fi

SESSION_NAME="${1:-claude}"
WORK_DIR="${2:-$PWD}"

if ! command -v tmux > /dev/null 2>&1; then
    echo "Error: tmux is not installed. Install with: brew install tmux" >&2
    exit 1
fi

if ! command -v claude > /dev/null 2>&1; then
    echo "Error: claude CLI is not installed." >&2
    exit 1
fi

if [ ! -d "$WORK_DIR" ]; then
    echo "Error: working directory '$WORK_DIR' does not exist." >&2
    exit 1
fi

# Already inside tmux: launch claude in the current pane.
if [ -n "$TMUX" ]; then
    echo "Already inside tmux session. Launching Claude Code directly..."
    echo "Agent team panes will auto-split in this session."
    cd "$WORK_DIR"
    exec claude
fi

# On name conflict, append a random suffix until we find a free session name.
if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
    BASE_NAME="$SESSION_NAME"
    while tmux has-session -t "$SESSION_NAME" 2>/dev/null; do
        SUFFIX=$(LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom | head -c 4)
        SESSION_NAME="${BASE_NAME}-${SUFFIX}"
    done
    echo "Session '$BASE_NAME' already exists; using '$SESSION_NAME' instead." >&2
fi

# Create a new session with claude as the initial command.
echo "Starting tmux session '$SESSION_NAME' in $WORK_DIR..."
tmux new-session -d -s "$SESSION_NAME" -c "$WORK_DIR" claude
tmux set-option -t "$SESSION_NAME" mouse on
exec tmux attach-session -t "$SESSION_NAME"
