-- Eye candy. None of it sets colours of its own: everything follows the current
-- colorscheme (vscode), so the theme stays as it is.

---@type LazySpec
return {
  -- cursor trail that smears between positions
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      smear_between_buffers = true,
      -- Smearing while typing replaced the cursor with a thin underline and lagged,
      -- so only animate real jumps.
      smear_insert_mode = false,
      smear_to_cmd = false,
      min_horizontal_distance_smear = 4,
      min_vertical_distance_smear = 2,
      stiffness = 0.8,
      trailing_stiffness = 0.5,
      distance_stop_animating = 0.5,
    },
  },

  -- flash the text that was yanked, pasted or undone
  {
    "rachartier/tiny-glimmer.nvim",
    event = "VeryLazy",
    priority = 10,
    opts = {
      overwrite = {
        yank = { enabled = true },
        paste = { enabled = true },
        undo = { enabled = true },
        redo = { enabled = true },
      },
    },
  },

  -- tint the line number and cursor line by mode
  {
    "mvllow/modes.nvim",
    event = "VeryLazy",
    opts = {
      set_cursor = false, -- leave the cursor to smear-cursor
      line_opacity = 0.12,
      set_number = true,
    },
    config = function(_, opts)
      require("modes").setup(opts)
      -- modes.nvim swaps the selection colour for a faint tint of its own that is
      -- almost invisible on a transparent background. Keep the theme's selection.
      local function keep_theme_selection()
        for _, group in ipairs { "ModesVisualVisual", "ModesSelectVisual", "ModesReplaceVisual" } do
          vim.api.nvim_set_hl(0, group, { link = "Visual" })
        end
      end
      keep_theme_selection()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = keep_theme_selection })

      -- modes.nvim redraws as soon as the mode becomes normal. The picker preview runs
      -- `:normal` while you type, which flips the mode for an instant, and redrawing
      -- right then pulls the prompt cursor back a column ("beta" came out as "etab").
      -- Wait a tick and only reset when normal mode is really on.
      for _, autocmd in ipairs(vim.api.nvim_get_autocmds { event = "ModeChanged", pattern = "*:n" }) do
        local reset = autocmd.callback
        if type(reset) == "function" and debug.getinfo(reset, "S").source:find("modes.nvim", 1, true) then
          vim.api.nvim_del_autocmd(autocmd.id)
          vim.api.nvim_create_autocmd("ModeChanged", {
            pattern = { "*:n", "*:ni*" },
            desc = "Reset mode colours once normal mode has settled",
            callback = function()
              local win = vim.api.nvim_get_current_win()
              vim.schedule(function()
                if vim.api.nvim_win_is_valid(win) and vim.api.nvim_get_mode().mode:match "^n" then
                  vim.api.nvim_win_call(win, function() reset() end)
                end
              end)
            end,
          })
        end
      end
    end,
  },

  -- command line and messages as floating popups with icons
  {
    "folke/noice.nvim",
    opts = {
      presets = { lsp_doc_border = true },
      cmdline = {
        format = {
          cmdline = { icon = "" },
          search_down = { icon = " " },
          search_up = { icon = " " },
          lua = { icon = "" },
          help = { icon = "󰋖" },
        },
      },
      views = {
        cmdline_popup = { border = { style = "rounded", padding = { 0, 1 } } },
        popupmenu = { border = { style = "rounded", padding = { 0, 1 } } },
      },
    },
  },

  -- notifications ("the logger"), start screen and indent guides
  {
    "folke/snacks.nvim",
    opts = {
      notifier = { style = "fancy", timeout = 3500, top_down = false },
      indent = {
        animate = { enabled = true, duration = { step = 15, total = 250 } },
        scope = { enabled = true, underline = false },
      },
      dashboard = {
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { icon = " ", title = "Recent files", section = "recent_files", indent = 2, padding = 1, limit = 6 },
          { icon = " ", title = "Projects", section = "projects", indent = 2, padding = 1, limit = 4 },
          { section = "startup" },
        },
      },
    },
  },

  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      options = {
        opt = {
          winborder = "rounded", -- rounded borders on every float
          cursorline = true,
          pumblend = 10,
          winblend = 10,
          fillchars = { eob = " ", vert = "▕", horiz = "▁" },
          list = false,
          laststatus = 3, -- one global statusline
        },
      },
    },
  },
}
