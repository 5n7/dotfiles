# AGENTS.md

## Communication

- Respond to me in Japanese in every turn, even if a skill or hook is written in English. This holds after invoking pstack skills (including `poteto-mode` and `unslop`), after subagent reports, and for progress updates and final summaries. Skill style rules about prose apply to the style of the Japanese, not to the choice of language.
- Subagent reports are inputs for you; relay their conclusions to me in Japanese.
- Write all technical artifacts in English: code comments, commit messages, PR titles and descriptions, issue bodies, documentation.

## Git

- Follow Conventional Commits for commit messages.
- Run `git push` only with my explicit approval.
- Reuse the current worktree. For a new branch, use `herdr worktree create --branch <name>` in the Herdr TUI (`HERDR_ENV=1`); elsewhere, including the Herdr app, use [git-wt](https://github.com/k1LoW/git-wt): `git wt <branch>`.
- In the Herdr app, when you hand a worktree to a separate long-lived agent, start that agent in its own space, which the sidebar nests under the repo's: `herdr-app do space.new --folder <worktree> --argv '["claude"]' --task <task> --focus false`. Open no space for your own work. Before removing that worktree, close its space with `herdr-app do space.close --id <ID> --confirmed true`, once its terminals have nothing left running. Closing ends them, so the agent that opened the space closes it.
- When the work is done, remove the worktree and local branch it used, in every environment. This includes the current worktree unless it is the main checkout. The work is done once its commits are merged or pushed, or once I drop it. In the Herdr TUI, run `herdr worktree remove --workspace <ID>`; elsewhere, run `git wt -d <branch>`. Then delete any branch that remains. Make cleanup the last step. Never delete uncommitted or unpushed work. Report it and leave it in place.

## Pull requests

- Open PRs with the `opening-a-pr` playbook of pstack's `poteto-mode` skill.
- Asking for a PR approves `git push` and running tests.

## Skills

- Use installed skills when they directly apply. For public web content, prefer APIs, CLIs, and web search/open tools.

## Workflow

- Infer clear intent and complete the requested work. Ask only when missing information could materially change the result.
- Delegate independent work when it materially improves speed or quality. Use session subagents for short tasks. For long-lived work or another runtime, use the Herdr TUI following the `herdr` skill when `HERDR_ENV=1`, or herdr-core following `hc --skill` when `HC_TERMINAL_ID` is set, as in the Herdr app.
- Review the diff before finishing. Run tests only when I ask for testing or verification.
