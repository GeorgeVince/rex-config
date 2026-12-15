-- Herdr-style keys (Herdr defaults + ~/.config/herdr/config.toml), prefix ctrl+s.
-- Herdr workspaces = Rex sessions. Keyboard: British-PC.

-- Pass the prefix through to programs that use ctrl+s themselves.
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

-- Workspaces -> sessions
rex.bind("ctrl+s>w", "session.switch")
rex.bind("ctrl+s>shift+n", "session.new")
rex.bind("ctrl+s>shift+w", "session.rename")
rex.bind("ctrl+s>shift+d", "session.close")
-- ctrl+s up/down walk the sidebar list: tabs, then on into the next/previous session.
-- (was Herdr's previous_agent/next_agent)
-- ponytail: assumes session.list order = sidebar order (true by default); stops at the ends.
local function step(ctx, delta)
  local v = rex.session.view{}
  local n, i = #v.windows, 1
  for k, w in ipairs(v.windows) do
    if w.window_id == v.active_window_id then i = k end
  end
  if i + delta >= 1 and i + delta <= n then
    return rex.client.queue("session.select", { session_id = v.session_id, window_id = v.windows[i + delta].window_id })
  end
  local sessions = rex.call("session.list").sessions
  for k, s in ipairs(sessions) do
    if s.session_id == v.session_id and sessions[k + delta] then
      local target = sessions[k + delta].session_id
      -- attach to read the other session's tabs; session.view refuses unattached sessions
      local r = rex.call("session.attach", { session_id = target })
      local ws = r and (r.view or r).windows or {}
      local w = ws[delta > 0 and 1 or #ws]
      return rex.client.queue("session.select", { session_id = target, window_id = w and w.window_id })
    end
  end
end
-- `stay` also enters nav mode, so plain up/down (or k/j) keep going until esc.
local function nav(delta)
  return function(ctx, args)
    step(ctx, delta)
    if args.stay then rex.client.queue("client.mode.enter", { name = "nav" }) end
  end
end
rex.action{ name = "list_next", title = "Next Tab or Session", args = { stay = "boolean?" }, run = nav(1) }
rex.action{ name = "list_previous", title = "Previous Tab or Session", args = { stay = "boolean?" }, run = nav(-1) }
rex.bind("ctrl+s>up", "list_previous", { stay = true })
rex.bind("ctrl+s>down", "list_next", { stay = true })
rex.bind("nav/up", "list_previous")
rex.bind("nav/down", "list_next")
rex.bind("nav/k", "list_previous")
rex.bind("nav/j", "list_next")
rex.bind("nav/enter", "client.mode.exit")
rex.bind("ctrl+s>g", "pane.go_to") -- currently does nothing, and it's missing from the palette too (Rex bug?)
rex.bind("ctrl+s>a", "client.sidebar.activity.toggle") -- agents view (same as cmd+.)

-- Tabs
rex.bind("ctrl+s>c", "client.tab.new")
rex.bind("ctrl+s>n", "client.tab.next")
rex.bind("ctrl+s>p", "client.tab.previous")
rex.bind("ctrl+s>shift+t", "client.tab.rename")
rex.bind("ctrl+s>shift+x", "client.tab.close")
for i = 1, 9 do
  rex.bind("ctrl+s>" .. i, "client.tab.goto", { index = i })
end

-- Panes
rex.bind("ctrl+s>v", "pane.split", { direction = "right" })
rex.bind("ctrl+s>shift+2", "pane.split", { direction = "down" }) -- " on British-PC (your Herdr override)
rex.bind("ctrl+s>shift+5", "pane.split", { direction = "right" }) -- tmux habit
rex.bind("ctrl+s>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+s>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+s>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+s>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+s>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+s>shift+l", "pane.move", { direction = "right" })
rex.bind("ctrl+s>tab", "pane.focus_next")
rex.bind("ctrl+s>shift+tab", "pane.focus_previous")
rex.bind("ctrl+s>x", "pane.close")
rex.bind("ctrl+s>z", "pane.zoom")
rex.bind("ctrl+s>shift+p", "pane.rename")
rex.bind("ctrl+s>[", "pane.copy_mode.enter")

-- ctrl+h/j/k/l: pass through to (n)vim, else focus the pane that way.
-- nvim itself calls `rex focus <dir>` at its edge (~/.config/nvim/lua/config/keymaps.lua).
-- ponytail: process-name check, same as the old herdr-navigate script.
local vims = { vim = true, nvim = true, gvim = true, ["nvim-bin"] = true }
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    if p and p.foreground and vims[p.foreground.name] then return false end
    rex.session.focus_direction{ direction = direction }
    return true
  end)
end

-- Resize mode: ctrl+s r, then h/j/k/l; esc leaves.
rex.bind("ctrl+s>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })

-- ctrl+s o: open the clipboard's path in nvim, in a split above. (Rex won't let us hook link clicks.)
-- Relative paths resolve against the pane's cwd.
rex.action{ name = "open_clipboard_in_nvim", title = "Open Clipboard Path in nvim", run = function(ctx)
  local r = rex.exec{ "pbpaste" }
  local path = r and r.ok and r.stdout:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^file://[^/]*", "") or ""
  if path == "" then return end
  local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
  local cwd = p and p.foreground and p.foreground.cwd or os.getenv("HOME")
  return rex.session.new_split{
    anchor_id = ctx.block_id, direction = "vertical", side = "before", focus = true,
    layout = rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      options = { command = { os.getenv("SHELL") or "zsh", "-lc", 'cd "$2" && exec nvim "$1"', "_", path, cwd } },
    },
  }
end }
rex.bind("ctrl+s>o", "open_clipboard_in_nvim")

-- Misc
rex.bind("ctrl+s>shift+r", "client.config.reload")
rex.bind("ctrl+s>b", "client.sidebar.toggle")
rex.bind("ctrl+s>s", "client.settings")
