return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    ft = { "markdown", "quarto", "codecompanion" },
    opts = {
      preset = "lazy",
      file_types = { "markdown", "quarto", "codecompanion" },
      render_modes = { "n", "c", "t" },
      code = {
        width = "block",
        left_pad = 1,
        right_pad = 1,
        min_width = 30,
      },
    },
  },
}