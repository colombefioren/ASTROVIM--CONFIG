return {
  {
    "stevearc/overseer.nvim",
    cmd = { "OverseerToggle", "OverseerRun", "OverseerTaskAction", "OverseerQuickAction" },
    opts = {
      dap = true,
      output = {
        use_terminal = true,
        preserve_output = false,
      },
      task_list = { direction = "bottom" },
    },
    keys = {
      { "<leader>oo", "<Cmd>OverseerToggle<CR>", desc = "Overseer toggle" },
      { "<leader>or", "<Cmd>OverseerRun<CR>", desc = "Overseer run" },
    },
  },
}