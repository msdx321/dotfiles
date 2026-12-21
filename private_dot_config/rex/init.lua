-- Works from any app.
rex.bind("cmd+t", "client.visibility.toggle")

rex.bind("cmd+n", "client.tab.new")
rex.bind("cmd+r", "client.tab.rename")

rex.bind("cmd+d", "pane.split.down")
rex.bind("cmd+shift+d", "pane.split.right")
rex.bind("cmd+alt+enter", "pane.zoom")

rex.bind("ctrl+shift+5", "pane.split.right") -- Ctrl+%
rex.bind("ctrl+shift+'", "pane.split.down") -- Ctrl+"
rex.bind("ctrl+shift+z", "pane.zoom")

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+shift+" .. key, "pane.focus." .. direction)
  rex.bind("ctrl+cmd+" .. direction, "pane.resize", { direction = direction })
end

rex.bind("ctrl+shift+p", "client.tab.previous")
rex.bind("ctrl+shift+n", "client.tab.next")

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

rex.bind("ctrl+shift+b", "last_tab")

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

rex.bind("cmd+alt+g", "lazygit")

rex.action {
  name = "show_active_tab",
  title = "Show Server's Active Tab",
  run = function()
    local view = assert(rex.session.view {})
    rex.client.queue("session.select", { session_id = view.session_id, window_id = view.active_window_id })
  end,
}
