local shell = "com.superlogical.terminal.shell"

local function foreground_cwd()
	local p, err = rex.block.call("com.superlogical.terminal", "process", {})
	if p == nil then
		error(err, 0)
	end
	return (p.foreground and p.foreground.cwd) or p.home
end

-- The server's PATH is only the system's, so commands run in a login shell.
-- An action has 30 seconds in all, so each command gets less.
local function login_shell(script, opts, ...)
	local r, err = rex.exec({ "/bin/zsh", "-lc", script, "zsh", ... }, opts)
	if r == nil then
		error(err, 0)
	end
	if not r.ok then
		error(r.stderr, 0)
	end
	return r.stdout
end

-- Each ghq repository, labeled as its session: its name, or owner/name when
-- two share a name.
local function list_repos()
	local repos, seen = {}, {}
	for path in login_shell("ghq list -p", { timeout = 5 }):gmatch("[^\n]+") do
		local repo = { path = path, name = path:match("[^/]+$") }
		table.insert(repos, repo)
		seen[repo.name] = (seen[repo.name] or 0) + 1
	end
	for _, r in ipairs(repos) do
		r.label = seen[r.name] > 1 and r.path:match("([^/]+/[^/]+)$") or r.name
	end
	return repos
end

local function repo_at(dir)
	for _, r in ipairs(list_repos()) do
		if dir == r.path or dir:sub(1, #r.path + 1) == r.path .. "/" then
			return r
		end
	end
end

local function session_labels()
	local list, err = rex.call("session.list")
	if list == nil then
		error(err, 0)
	end
	local ids = {}
	for _, s in ipairs(list.sessions) do
		ids[s.label] = s.session_id
	end
	return ids
end

-- Shows the session with this label, creating it in dir if none is open. With
-- tab, an open session also gets a tab in dir that runs tab.command.
local function open_session(label, dir, tab)
	local layout = rex.layout.block({ flavor = shell, options = { cwd = dir, command = tab and tab.command } })
	local id = session_labels()[label]
	if id == nil then
		local s, err = rex.call("session.create", { label = label, initial_windows = { { layout = layout } } })
		if s == nil then
			error(err, 0)
		end
		id = s.session_id
	elseif tab ~= nil then
		-- new_window fails unless this connection is attached to the session.
		local _, err = rex.call("session.attach", { session_id = id })
		if err == nil then
			_, err = rex.session.new_window({ session_id = id, layout = layout })
		end
		if err ~= nil then
			error(err, 0)
		end
	end
	rex.client.queue("session.select", { session_id = id })
end

rex.action({
	name = "repo_session",
	title = "Go to Repository…",
	description = "Shows the session of a ghq repository, opening it if needed.",
	category = "Session",
	run = function()
		local repos, open, home = list_repos(), session_labels(), os.getenv("HOME")
		local items, by_path = {}, {}
		for _, r in ipairs(repos) do
			by_path[r.path] = r
			table.insert(items, {
				id = r.path,
				title = r.label,
				subtitle = r.path:sub(1, #home) == home and "~" .. r.path:sub(#home + 1) or r.path,
				icon = "folder",
				detail = open[r.label] and "open" or nil,
			})
		end
		local path = rex.ui.pick({ title = "Go to repository", placeholder = "Filter repositories", items = items })
		if path == nil then
			return
		end
		local r = by_path[path]
		open_session(r.label, r.path)
	end,
})

rex.action({
	name = "claude_tab",
	title = "New Claude Code Tab",
	description = "Starts Claude Code in a tab of the focused pane's repository session.",
	category = "Tab",
	run = function()
		local dir = foreground_cwd()
		local r = repo_at(dir)
		open_session(r and r.label or dir:match("([^/]+)/*$"), dir, { command = { "claude" } })
	end,
})

rex.action({
	name = "worktree_tab",
	title = "New Worktree Tab…",
	description = "Creates a git worktree for a branch with git-wt and opens it in a tab of its repository session.",
	category = "Tab",
	args = { branch = "string?" },
	run = function(_, args)
		local dir = foreground_cwd()
		local r = repo_at(dir)
		if r == nil then
			error(dir .. " is not in a ghq repository", 0)
		end
		local branch = args.branch
			or rex.ui.input({
				title = "New worktree",
				placeholder = "Branch",
				confirm = "Create worktree",
			})
		if branch == nil or branch == "" then
			return
		end
		local out = login_shell('git wt --nocd "$1"', { cwd = dir, timeout = 15 }, branch)
		open_session(r.label, out:match("([^\n]+)%s*$"), {})
	end,
})

rex.bind("ctrl+f>ctrl+f", "pane.send_key", { key = "ctrl+f" })

rex.bind("ctrl+f>shift+n", "session.new")
rex.bind("ctrl+f>s", "repo_session")
rex.bind("ctrl+f>n", "session.next")
rex.bind("ctrl+f>p", "session.previous")
rex.bind("ctrl+f>shift+w", "session.rename")
rex.bind("ctrl+f>shift+d", "session.close")

rex.bind("ctrl+f>c", "client.tab.new")
rex.bind("ctrl+f>a", "claude_tab")
rex.bind("ctrl+f>shift+g", "worktree_tab")
rex.bind("ctrl+f>tab", "client.tab.next")
rex.bind("ctrl+f>shift+tab", "client.tab.previous")
for i = 1, 9 do
	rex.bind("ctrl+f>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+f>shift+t", "client.tab.rename")
rex.bind("ctrl+f>m", "client.tab.unread")
rex.bind("ctrl+f>shift+x", "client.tab.close")

rex.bind("ctrl+f>\\", "pane.split.right")
rex.bind("ctrl+f>-", "pane.split.down")
rex.bind("ctrl+f>h", "pane.focus.left")
rex.bind("ctrl+f>j", "pane.focus.down")
rex.bind("ctrl+f>k", "pane.focus.up")
rex.bind("ctrl+f>l", "pane.focus.right")
rex.bind("ctrl+f>z", "pane.zoom")
rex.bind("ctrl+f>shift+e", "pane.balance")
rex.bind("ctrl+f>t", "pane.new_floating")
rex.bind("ctrl+f>v", "pane.copy_mode.enter")
-- Cmd+W's close rather than pane.close, so the last pane of a tab takes the tab
-- with it, and the last tab its window.
rex.bind("ctrl+f>x", "client.close")

rex.bind("ctrl+f>space", "client.palette.toggle")
rex.bind("ctrl+f>g", "pane.go_to")
rex.bind("ctrl+f>o", "client.sidebar.activity.toggle")
rex.bind("ctrl+f>b", "client.sidebar.toggle")
