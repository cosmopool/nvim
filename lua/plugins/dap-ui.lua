local config = function()
  local imported, dapui = pcall(require, "dapui")
  if not imported then
    return
  end

  ---@diagnostic disable-next-line: redefined-local
  local imported, dap = pcall(require, "dap")
  if not imported then
    return
  end

  dapui.setup({
    layouts = {
      {
        elements = {
          {
            id = 'scopes',
            size = 0.35,
          },
          {
            id = 'watches',
            size = 0.25,
          },
          {
            id = 'breakpoints',
            size = 0.25,
          },
          {
            id = 'stacks',
            size = 0.15,
          },
        },
        position = 'left',
        size = 0.2,
      },
      {
        elements = {
          {
            id = 'repl',
            size = 0.8,
          },
          {
            id = 'console',
            size = 0.2,
          },
        },
        position = 'right',
        size = 0.35,
      },
    },

  })

  dap.listeners.after.event_initialized["dapui_config"] = function()
    vim.defer_fn(function()
      local ok, err = pcall(dapui.open)
      if not ok then
        vim.notify("DAP UI failed to open: " .. err, vim.log.levels.WARN)
      end
    end, 100)
  end
  dap.listeners.after.event_terminated["dapui_config"] = function()
    pcall(dapui.close)
  end
  dap.listeners.after.event_exited["dapui_config"] = function()
    pcall(dapui.close)
  end
end

return {
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "nvim-dap", "folke/lazydev.nvim" },
    event = "VeryLazy",
    config = config,
  },
}
