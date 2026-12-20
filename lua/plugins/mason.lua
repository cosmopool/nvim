-- Servers that need Node.js at runtime (installed from npm). There's no Node on
-- this system, so never install or start them.
local requires_node = { "bashls", "jsonls", "pyright", "sqlls", "yamlls" }

local function mason_lspconfig()
  -- Completion capabilities for every server (mason-lspconfig v2 enables
  -- servers through vim.lsp.enable, so `handlers` no longer run).
  vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

  require('mason-lspconfig').setup({
    ensure_installed = {
      "lua_ls",
      "zk",
      "zls",
      "clangd",
      "cmake",
      --"omnisharp-mono",
      "gopls",
      "rust_analyzer",
      "ols",
      -- "sourcekit",
    },
    -- v2 enables every installed server by default; keep the Node ones off.
    -- stylua is a formatter here; this lspconfig has no `stylua` server config.
    -- vls needs the V toolchain, which isn't installed.
    automatic_enable = { exclude = vim.list_extend({ "stylua", "vls" }, requires_node) },
  })
end

return {
  {
    "mason-org/mason.nvim",
    tag = "v2.3.1",
    opts = { PATH = "append" },
    config = function()
      require("mason").setup({
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
          }
        }
      })
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    tag = "v2.3.0",
    config = mason_lspconfig,
  },
}
