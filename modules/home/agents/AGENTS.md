# AGENTS.md

## Communication

- Respond to me in Japanese in every turn, even if a skill or hook is written in English. This holds after invoking pstack skills (including `poteto-mode` and `unslop`), after subagent reports, and for progress updates and final summaries. Skill style rules about prose apply to the style of the Japanese, not to the choice of language.
- Subagent reports are inputs for you; relay their conclusions to me in Japanese.
- Write all technical artifacts in English: code comments, commit messages, PR titles and descriptions, issue bodies, documentation.

## Git

- Follow Conventional Commits for commit messages.
- Run `git push` only with my explicit approval.
- Reuse the current worktree. For a new branch, use [git-wt](https://github.com/k1LoW/git-wt): `git wt <branch>`.
- In the Herdr app (`HC_TERMINAL_ID` is set), when I ask you to change a repository and you are in its main checkout, call `EnterWorktree` with the branch name as `name` before editing.
- When the work is done, remove the worktree and local branch it used. This includes the current worktree unless it is the main checkout. The work is done once its commits are merged or pushed, or once I drop it. Run `git wt -d <branch>`, or for a worktree this session entered, `ExitWorktree` with `action: "remove"` and `discard_changes: true`; its hook runs `git wt -d`. Then delete any branch that remains. Make cleanup the last step. Never delete uncommitted or unpushed work. Report it and leave it in place.

## Pull requests

- Open PRs with the `opening-a-pr` playbook of pstack's `poteto-mode` skill.
- Asking for a PR approves `git push` and running tests.

## Skills

- Use installed skills when they directly apply. For public web content, prefer APIs, CLIs, and web search/open tools.

## Shell commands

- Permission checks stop commands they cannot parse, even in bypass mode, and a waiting subagent looks like a running one. Keep commands simple and POSIX-compatible, put longer scripts in a file, and give `rm` literal paths without variables or wildcards. Tell subagents the same.
- If a command still needs my approval, wait for it. Never reword a command to get past the check.

## Workflow

- Infer clear intent and complete the requested work. Ask only when missing information could materially change the result.
- Delegate independent work when it materially improves speed or quality. Use session subagents for short tasks. For long-lived work or another runtime, use herdr-core following `hc --skill` when `HC_TERMINAL_ID` is set, as in the Herdr app.
- Review the diff before finishing. Run tests only when I ask for testing or verification.
