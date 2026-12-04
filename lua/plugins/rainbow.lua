-- Bracket pair colours matching VS Code's dark theme.

---@type LazySpec
return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    opts = {
      highlight = { "RainbowDelimiterYellow", "RainbowDelimiterViolet", "RainbowDelimiterBlue" },
    },
  },
  {
    "AstroNvim/astroui",
    opts = {
      highlights = {
        init = {
          RainbowDelimiterYellow = { fg = "#ffd700" },
          RainbowDelimiterViolet = { fg = "#da70d6" },
          RainbowDelimiterBlue = { fg = "#179fff" },
        },
      },
    },
  },
}
