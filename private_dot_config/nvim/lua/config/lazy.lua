local root = vim.fn.stdpath("data") .. "/lazy/"
local install = vim.g.dotfiles_install == 1
local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"

local function ready()
  if
    vim.fn.has("nvim-0.11.2") == 0
    or not vim.uv.fs_stat(root .. "lazy.nvim/lua/lazy/init.lua")
    or not vim.uv.fs_stat(root .. "LazyVim/lua/lazyvim/plugins/init.lua")
  then
    return false
  end
  if install then
    return true
  end

  -- Avoid loading a partial plugin set after an interrupted installation.
  if vim.fn.filereadable(lockfile) == 0 then
    return false
  end
  local ok, missing = pcall(vim.json.decode, table.concat(vim.fn.readfile(lockfile), "\n"))
  if not ok or type(missing) ~= "table" or not missing.LazyVim then
    return false
  end
  for name, kind in vim.fs.dir(root) do
    if kind == "directory" then
      missing[name] = nil
    elseif name:match("%.cloning$") then
      return false
    end
  end
  return next(missing) == nil
end

if not ready() then
  vim.opt.number = true
  return
end

vim.opt.rtp:prepend(root .. "lazy.nvim")

-- Lazy writes its lock after a restore, including partial failures.
if install then
  local copy = vim.fn.tempname()
  assert(vim.uv.fs_copyfile(lockfile, copy))
  lockfile = copy
end

require("lazy").setup({
  lockfile = lockfile,
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- import/override with your plugins
    { import = "plugins" },
    {
      "nvim-treesitter/nvim-treesitter",
      opts = function(_, opts)
        opts.ensure_installed = {}
      end,
    },
    {
      "mason-org/mason.nvim",
      opts = {
        registry_cache = { refresh = false },
        ui = { check_outdated_packages_on_open = false },
      },
    },
  },
  defaults = {
    -- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
    -- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
    lazy = false,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { missing = install, colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = false },
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
