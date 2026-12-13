return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
      { "nvim-treesitter/nvim-treesitter", lazy = true },
    },
    cmd = {
      "CodeCompanionChat",
      "CodeCompanionActions",
      "CodeCompanion",
      "CodeCompanionCmd",
    },
    keys = {
      { "<leader>cc", "<cmd>CodeCompanionChat<CR>", desc = "CodeCompanion chat" },
      { "<leader>ca", "<cmd>CodeCompanionActions<CR>", desc = "CodeCompanion actions" },
      { "<leader>ci", "<cmd>CodeCompanion<CR>", mode = { "n", "v" }, desc = "CodeCompanion inline" },
      { "ga", "<cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "CodeCompanion actions" },
    },
    opts = function()
      -- The API key is read from the FREEINFERENCE_API_KEY environment
      -- variable at request time; it is NOT stored in this file.
      -- Set it once in your shell profile:
      --   export FREEINFERENCE_API_KEY=your-key-here
      return {
        adapters = {
          http = {
            freeinference = function()
              return require("codecompanion.adapters").extend("openai_compatible", {
                env = {
                  url = "https://freeinference.org",
                  api_key = "FREEINFERENCE_API_KEY",
                },
                schema = {
                  model = {
                    default = "glm-5.3-flash",
                  },
                },
              })
            end,
          },
        },
        interactions = {
          chat = {
            adapter = "freeinference",
          },
          inline = {
            adapter = "freeinference",
          },
        },
        display = {
          chat = {
            start_in_insert_mode = true,
            show_header_separator = false,
            separator = "─",
            show_token_count = false,
            show_settings = false,
            show_context = false,
            fold_context = false,
            show_reasoning = true,
            intro_message = "",
            window = {
              layout = "vertical",
              position = "right",
              full_height = true,
              width = 0.35,
            },
          },
          input = {
            title = "  CodeCompanion",
          },
        },
      }
    end,
  },
}