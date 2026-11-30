# WorktreeCreate hook: Claude Code's worktrees (EnterWorktree, --worktree,
# isolated subagents) come from git-wt, so they get its folder, a branch named
# after the worktree, the copied ignored files and wt.hook.
# Claude Code reads the last line of stdout as the worktree's path, and git-wt
# prints it there.

input=$(cat)
name=$(jq -er .name <<<"$input")
cd "$(jq -er .cwd <<<"$input")"
git wt --nocd "$name" | tail -n 1
