# WorktreeRemove hook: removes a worktree that worktree-create.sh made with
# git wt -d, which refuses one holding uncommitted work and keeps an unmerged
# branch. A refusal exits non-zero, so Claude Code keeps the worktree.

input=$(cat)
path=$(jq -er .worktree_path <<<"$input")
cd "$(git -C "$path" rev-parse --path-format=absolute --git-common-dir)/.."
git wt -d "$path" >&2
