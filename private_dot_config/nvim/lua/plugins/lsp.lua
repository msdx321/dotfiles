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
          opts.servers[name] = false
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
