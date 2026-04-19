#!/bin/bash

set -e

usage() {
    echo "Usage: $(basename "$0") <worktree_name> [base_branch]"
    echo ""
    echo "  Create a worktree at ./worktree/<worktree_name> under the current directory,"
    echo "  create a new branch with the same name, and launch claude inside tmux."
    echo ""
    echo "  If base_branch is omitted, the new branch is based on the current HEAD."
}

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    usage
    exit 1
fi

case "$1" in
    -h|--help)
        usage
        exit 0
        ;;
esac

WORKTREE_NAME="$1"
BASE_BRANCH="${2:-HEAD}"

if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: current directory is not a git repository." >&2
    exit 1
fi

if ! command -v tmux > /dev/null 2>&1; then
    echo "Error: tmux is not installed." >&2
    exit 1
fi

if ! command -v claude > /dev/null 2>&1; then
    echo "Error: claude CLI is not installed." >&2
    exit 1
fi

# Resolve a name that is free across branch, worktree path, and tmux session.
# On any collision, append a short random suffix and retry.
ORIGINAL_NAME="$WORKTREE_NAME"
attempts=0
while :; do
    WORKTREE_PATH="$PWD/worktree/$WORKTREE_NAME"
    TMUX_NAME="${WORKTREE_NAME//[.:]/_}"
    if ! git show-ref --verify --quiet "refs/heads/$WORKTREE_NAME" \
        && [ ! -e "$WORKTREE_PATH" ] \
        && ! tmux has-session -t "=$TMUX_NAME" 2>/dev/null; then
        break
    fi
    attempts=$((attempts + 1))
    if [ "$attempts" -gt 16 ]; then
        echo "Error: could not find a free name after $attempts attempts." >&2
        exit 1
    fi
    WORKTREE_NAME="${ORIGINAL_NAME}-$(printf '%04x' $((RANDOM % 65536)))"
done

git worktree add -b "$WORKTREE_NAME" "$WORKTREE_PATH" "$BASE_BRANCH"

if [ -n "$TMUX" ]; then
    tmux split-window -c "$WORKTREE_PATH" claude
else
    tmux new-session -s "$TMUX_NAME" -c "$WORKTREE_PATH" claude
fi
