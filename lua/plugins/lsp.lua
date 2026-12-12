return {
  {
    "SmiteshP/nvim-navic",
    lazy = true,
    event = "VeryLazy",
    dependencies = { "neovim/nvim-lspconfig" },
    opts = {
      lsp = {
        auto_attach = true,
      },
      highlight = false,
      separator = " > ",
      depth_limit = 5,
    },
  },
}