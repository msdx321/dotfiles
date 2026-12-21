local prefix = "ctrl+a>"

-- Works from any app.
rex.bind("cmd+t", "client.visibility.toggle")

-- Sessions
rex.bind(prefix .. "s", "session.switch")
rex.bind(prefix .. "shift+4", "session.rename") -- $
rex.bind(prefix .. "shift+9", "session.previous") -- (
rex.bind(prefix .. "shift+0", "session.next") -- )
rex.bind(prefix .. "w", "pane.go_to")

-- Tabs
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. ",", "client.tab.rename")
rex.bind(prefix .. "n", "client.tab.next")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. "ctrl+n", "client.tab.next")
rex.bind(prefix .. "ctrl+p", "client.tab.previous")
rex.bind(prefix .. "shift+7", "client.tab.close") -- &

for index = 1, 9 do
  rex.bind(prefix .. index, "client.tab.goto", { index = index })
end
rex.bind(prefix .. "0", "client.tab.goto", { index = -1 })

rex.action {
  name = "last_tab",
  title = "Switch to Last Used Tab",
  run = function()
    -- Navigate Back also visits panes and other sessions.
    local view = assert(rex.session.view {})
    local previous = assert(rex.call("focus_history.reverse", {
      session_id = view.session_id,
      not_window_id = view.active_window_id,
    }))
    if previous.reversed then
      rex.client.queue("session.select", { session_id = previous.session_id, window_id = previous.window_id })
    end
  end,
}

rex.bind(prefix .. "b", "last_tab")

-- Panes
rex.bind(prefix .. "shift+5", "pane.split.right") -- %
rex.bind(prefix .. "shift+'", "pane.split.down") -- "
rex.bind(prefix .. "o", "pane.focus_next")
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "=", "pane.balance")
rex.bind(prefix .. "shift+1", "pane.move_to_new_tab") -- !
rex.bind(prefix .. "x", "pane.close")

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind(prefix .. key, "pane.focus." .. direction)
  rex.bind(prefix .. direction, "pane.focus." .. direction)
  rex.bind(prefix .. "shift+" .. key, "pane.move." .. direction)
  rex.bind(prefix .. "ctrl+" .. direction, "pane.resize", { direction = direction })
  rex.bind("ctrl+cmd+" .. direction, "pane.resize", { direction = direction })
end

-- Copy mode and prefix controls
rex.bind(prefix .. "[", "pane.copy_mode.enter")
rex.bind(prefix .. "]", "pane.paste")
rex.bind(prefix .. "r", "client.config.reload")
rex.bind(prefix .. "shift+r", "client.config.reload")
rex.bind(prefix .. "shift+/", "client.key_hints.show") -- ?
rex.bind(prefix .. "ctrl+a", "pane.send_key", { key = "ctrl+a" })

rex.action {
  name = "file_browser",
  title = "Open File Browser",
  run = function(ctx)
    local pane = assert(rex.session.describe_block { block_id = ctx.block_id }).block
    local process = assert(rex.block.call("com.superlogical.terminal", "process", {}))
    local cwd = assert(process.foreground and process.foreground.cwd, "No foreground working directory")
    return assert(rex.session.new_split {
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side = "after",
      focus = true,
      layout = rex.layout.block {
        flavor = "com.superlogical.fs.browser",
        host = pane.host,
        options = { working_dir = cwd },
      },
    })
  end,
}

rex.bind(prefix .. "e", "file_browser")

rex.action {
  name = "lazygit",
  title = "Open LazyGit",
  run = function(ctx)
    local pane = assert(rex.session.describe_block { block_id = ctx.block_id }).block
    local process = assert(rex.block.call("com.superlogical.terminal", "process", {}))
    local cwd = assert(process.foreground and process.foreground.cwd, "No foreground working directory")
    return assert(rex.session.new_layer {
      window_id = assert(pane.window_id, "Pane has no window"),
      bounds = { 0, 0, 1, 1 },
      focus = true,
      layout = rex.layout.block {
        flavor = "com.superlogical.terminal.shell",
        label = "LazyGit",
        options = { command = { "lazygit" }, cwd = cwd },
      },
    })
  end,
}

rex.bind(prefix .. "f", "lazygit")

rex.action {
  name = "show_active_tab",
  title = "Show Server's Active Tab",
  run = function()
    local view = assert(rex.session.view {})
    rex.client.queue("session.select", { session_id = view.session_id, window_id = view.active_window_id })
  end,
}
