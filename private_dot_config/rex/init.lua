-- Works from any app.
rex.unbind("cmd+t", "client.tab.new")
rex.bind("cmd+t", "client.visibility.toggle")

rex.unbind("cmd+n", "session.new")
rex.bind("cmd+n", "client.tab.new")
rex.unbind("cmd+shift+n", "client.window.new")
rex.bind("cmd+shift+n", "session.new")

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

rex.bind("cmd+shift+b", "last_tab")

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

rex.bind("cmd+shift+e", "file_browser")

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

rex.bind("cmd+shift+f", "lazygit")

rex.action {
  name = "show_active_tab",
  title = "Show Server's Active Tab",
  run = function()
    local view = assert(rex.session.view {})
    rex.client.queue("session.select", { session_id = view.session_id, window_id = view.active_window_id })
  end,
}

-- Personal servers from .chezmoidata/rex.yaml, reached through the aliases in ~/.ssh/config.
for _, label in ipairs { "pi5-1", "pi5-2", "thor", "malizia", "tock" } do
  rex.host { label = label, endpoint = "ssh://" .. label .. "-mpi" }
end
