return {
  "AstroNvim/astrocore",
  opts = {
    mappings = {
      n = {
        ["<S-CR>"] = {
          function()
            local file = vim.fn.expand "%:p"
            local ft = vim.bo.filetype

            local commands = {
              python = "python " .. vim.fn.shellescape(file),
              c = "gcc " .. vim.fn.shellescape(file) .. " -o /tmp/nvim_run && /tmp/nvim_run",
              cpp = "g++ " .. vim.fn.shellescape(file) .. " -o /tmp/nvim_run && /tmp/nvim_run",
              javascript = "node " .. vim.fn.shellescape(file),
              typescript = "npx tsx " .. vim.fn.shellescape(file),
              java = "java " .. vim.fn.shellescape(file),
            }

            local command = commands[ft]

            if not command then
              vim.notify("No run command configured for filetype: " .. ft, vim.log.levels.WARN)
              return
            end

            local ok, snacks = pcall(require, "snacks")
            if ok and snacks.zen.win and snacks.zen.win:valid() then
              -- a split would open hidden behind the zen window
              require("toggleterm.terminal").Terminal
                :new({ cmd = command, direction = "float", close_on_exit = false })
                :toggle()
            else
              vim.cmd("botright split | terminal " .. command)
            end
          end,
          desc = "Run current file",
        },
      },
    },
  },
}
