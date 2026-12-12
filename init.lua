-- Herdr-style keys (Herdr defaults + ~/.config/herdr/config.toml), prefix ctrl+s.
-- Herdr workspaces = Rex sessions. Keyboard: British-PC.

-- Pass the prefix through to programs that use ctrl+s themselves.
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

-- Workspaces -> sessions
rex.bind("ctrl+s>w", "session.switch")
rex.bind("ctrl+s>shift+n", "session.new")
rex.bind("ctrl+s>shift+w", "session.rename")
rex.bind("ctrl+s>shift+d", "session.close")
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

-- Misc
rex.bind("ctrl+s>shift+r", "client.config.reload")
rex.bind("ctrl+s>b", "client.sidebar.toggle")
rex.bind("ctrl+s>s", "client.settings")
