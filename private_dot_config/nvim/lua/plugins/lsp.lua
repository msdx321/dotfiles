return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers.pyright = false

      -- LazyVim asks Mason to install each enabled, Mason-managed server.
      local packages = require("mason-lspconfig").get_mappings().lspconfig_to_package
      local registry = require("mason-registry")
      for name, server in pairs(opts.servers) do
        local package_name = packages[name]
        local uses_mason = type(server) ~= "table" or server.mason ~= false
        if uses_mason and package_name and not registry.is_installed(package_name) then
          -- Use a copy from PATH when there is one.
          local cmd = type(server) == "table" and server.cmd or (vim.lsp.config[name] or {}).cmd
          if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
            opts.servers[name] = vim.tbl_extend("force", type(server) == "table" and server or {}, { mason = false })
          else
            opts.servers[name] = false
          end
        end
      end
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = {}
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    optional = true,
    opts = function(_, opts)
      opts.ensure_installed = {}
      opts.automatic_installation = false
    end,
  },
}
