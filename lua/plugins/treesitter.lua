-- nvim-treesitter `main` branch: the plugin only installs parsers and queries.
-- Highlighting is Neovim's own (vim.treesitter.start), enabled per buffer below.
local ensure_installed = {
  "lua",
  "dart",
  "bash",
  "fish",
  "go",
  "json",
  "yaml",
  "v",
  "python",
  "c",
  "cpp",
  "rust",
  "markdown_inline",
  "markdown",
  "zig",
  "odin",
  "hyprlang",
}

local function start(buf)
  -- No-op (returns false) when there is no parser for the buffer's language.
  pcall(vim.treesitter.start, buf)
end

return {
  "nvim-treesitter/nvim-treesitter",
  commit = "4916d6592ede8c07973490d9322f187e07dfefac",
  lazy = false,
  priority = 1000,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup() -- default install_dir: stdpath("data") .. "/site"

    -- Async; a no-op for parsers already installed.
    ts.install(ensure_installed)

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
      callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then
          return
        end

        if vim.list_contains(ts.get_installed("parsers"), lang) then
          start(ev.buf)
        elseif vim.list_contains(ts.get_available(), lang) then
          -- Replaces the old `auto_install = true`.
          ts.install({ lang }):await(function(err)
            if not err then
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(ev.buf) then
                  start(ev.buf)
                end
              end)
            end
          end)
        else
          start(ev.buf) -- parsers bundled with Neovim (e.g. vimdoc, query)
        end
      end,
    })
  end,
}
