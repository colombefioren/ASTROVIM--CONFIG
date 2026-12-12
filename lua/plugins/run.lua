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

            -- run the .NET project that owns the file, from its own folder
            local project_dir
            if ft == "cs" then
              project_dir = vim.fs.root(file, function(name) return name:match "%.csproj$" ~= nil end)
                or vim.fs.root(file, function(name) return name:match "%.slnx?$" ~= nil end)
              if not project_dir then
                vim.notify("No .csproj or .sln found above this file", vim.log.levels.WARN)
                return
              end
              commands.cs = "dotnet run"
            end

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
              vim.cmd(
                "botright split | terminal "
                  .. (project_dir and ("cd " .. vim.fn.shellescape(project_dir) .. " && ") or "")
                  .. command
              )
            end
          end,
          desc = "Run current file",
        },
      },
    },
  },
}
