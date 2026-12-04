-- Start screen logo.

---@type LazySpec
return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = table.concat({
            " ██████╗ ██████╗  ██████╗ ██████╗ ",
            "██╔════╝██╔═══██╗██╔════╝██╔═══██╗",
            "██║     ██║   ██║██║     ██║   ██║",
            "██║     ██║   ██║██║     ██║   ██║",
            "╚██████╗╚██████╔╝╚██████╗╚██████╔╝",
            " ╚═════╝ ╚═════╝  ╚═════╝ ╚═════╝ ",
          }, "\n"),
        },
      },
    },
  },
  {
    "AstroNvim/astroui",
    opts = { highlights = { init = { SnacksDashboardHeader = { fg = "#569cd6" } } } },
  },
}
