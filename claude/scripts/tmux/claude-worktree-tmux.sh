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
WORKTREE_PATH="$PWD/worktree/$WORKTREE_NAME"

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

if git show-ref --verify --quiet "refs/heads/$WORKTREE_NAME"; then
    echo "Error: branch '$WORKTREE_NAME' already exists." >&2
    exit 1
fi

if [ -e "$WORKTREE_PATH" ]; then
    echo "Error: path '$WORKTREE_PATH' already exists." >&2
    exit 1
fi

git worktree add -b "$WORKTREE_NAME" "$WORKTREE_PATH" "$BASE_BRANCH"

# Replace characters that are not allowed in tmux session/window names
TMUX_NAME="${WORKTREE_NAME//[.:]/_}"

if [ -n "$TMUX" ]; then
    tmux split-window -c "$WORKTREE_PATH" claude
else
    tmux new-session -s "$TMUX_NAME" -c "$WORKTREE_PATH" claude
fi
