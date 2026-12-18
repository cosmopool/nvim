-- Neovim 0.13 removed the BufModifiedSet event, but harpoon v1 (unmaintained)
-- still registers `autocmd BufModifiedSet <buffer=N> set nomodified` when it
-- opens its menu, which throws E216. Swap that one command for buffer-local
-- autocmds that keep the menu unmodified (OptionSet doesn't fire when an edit
-- sets 'modified', so it can't stand in here).
local function without_bufmodifiedset(fn)
  return function(...)
    local cmd = vim.cmd
    vim.cmd = function(c)
      local buf = type(c) == "string" and tonumber(c:match("^autocmd BufModifiedSet <buffer=(%d+)>"))
      if not buf then
        return cmd(c)
      end
      vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
        buffer = buf,
        callback = function()
          vim.bo[buf].modified = false
        end,
      })
    end
    local ok, err = pcall(fn, ...)
    vim.cmd = cmd
    if not ok then
      error(err, 0)
    end
  end
end

local config = function()
  local mark = require("harpoon.mark")
  local ui = require("harpoon.ui")

  ui.toggle_quick_menu = without_bufmodifiedset(ui.toggle_quick_menu)

  vim.keymap.set("n", "<leader>ha", mark.add_file)
  vim.keymap.set("n", "<leader>hh", ui.toggle_quick_menu)

  -- vim.keymap.set("n", "<C-h>", function() ui.nav_file(1) end)
  vim.keymap.set("n", "<C-'>", function() ui.nav_file(1) end)
  vim.keymap.set("n", "<C-m>", function() ui.nav_file(2) end)
  vim.keymap.set("n", "<C-,>", function() ui.nav_file(3) end)
  vim.keymap.set("n", "<C-.>", function() ui.nav_file(4) end)
  vim.keymap.set("n", "<C-/>", function() ui.nav_file(5) end)

  -- local harpoon = require("harpoon")
  -- -- REQUIRED
  -- harpoon:setup()
  -- -- REQUIRED
  --
  -- vim.keymap.set("n", "<leader>ha", function() harpoon:list():add() end)
  -- vim.keymap.set("n", "<leader>hh", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
  --
  -- vim.keymap.set("n", "<C-'>", function() harpoon:list():select(1) end)
  -- vim.keymap.set("n", "<C-m>", function() harpoon:list():select(2) end)
  -- vim.keymap.set("n", "<C-,>", function() harpoon:list():select(3) end)
  -- vim.keymap.set("n", "<C-.>", function() harpoon:list():select(4) end)
  -- vim.keymap.set("n", "<C-/>", function() harpoon:list():select(5) end)
  -- vim.keymap.set("n", "<C-j>", function() harpoon:list():select(6) end)
  -- vim.keymap.set("n", "<C-k>", function() harpoon:list():select(7) end)
  -- vim.keymap.set("n", "<C-l>", function() harpoon:list():select(8) end)
  -- vim.keymap.set("n", "<C-;>", function() harpoon:list():select(9) end)
  --
  -- -- Toggle previous & next buffers stored within Harpoon list
  -- vim.keymap.set("n", "<S-K>", function() harpoon:list():prev() end)
  -- vim.keymap.set("n", "<S-L>", function() harpoon:list():next() end)
end

return {
  "ThePrimeagen/harpoon",
  -- branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = config,
  -- commit = "0378a6c428a0bed6a2781d459d7943843f374bce",
}
