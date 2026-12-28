local swift_root_markers = { "Package.swift", ".git", "project.yml", "Project.swift" }

local function config()
  vim.lsp.config("sourcekit", {
    capabilities = {
      workspace = {
        didChangeWatchedFiles = {
          dynamicRegistration = true,
        },
      },
    },
    filetypes = { "swift" },
    -- root_markers can't glob, so match the Xcode bundles by suffix.
    root_dir = function(bufnr, on_dir)
      on_dir(vim.fs.root(bufnr, function(name)
        return name:match("%.xcodeproj$") ~= nil
          or name:match("%.xcworkspace$") ~= nil
          or vim.list_contains(swift_root_markers, name)
      end))
    end,
    -- on_attach = function(arg1, arg2)
    --   vim.keymap.set("n", "<leader>xl", require "xbase.pickers.builtin".actions, { desc = "XBase picker" })
    --   vim.keymap.set("n", "<leader>xk", function()
    --     require "xbase.logger".toggle(false, true)
    --   end, { desc = "XBase logger" })
    --   -- return on_attach(arg1, arg2)
    -- end,
  })
  -- Ships with Xcode/Swift toolchains; skip where it isn't installed.
  if vim.fn.executable("sourcekit-lsp") == 1 then
    vim.lsp.enable("sourcekit")
  end
end

return {
  "neovim/nvim-lspconfig",
  tag = "v2.14.0",
  -- Not on a buffer event: vim.lsp.enable() re-fires FileType, and inside
  -- BufReadPost/BufNewFile that makes Neovim skip filetype detection for the
  -- first file opened, which leaves it without highlighting or LSP.
  lazy = false,
  dependencies = { "saghen/blink.cmp" },
  config = config,
}
