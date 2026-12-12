-- C# / .NET: Roslyn gives member completion plus completion of types from
-- namespaces that are not imported yet; accepting one adds the `using` line.
-- Language server features attach per buffer, so they also work in zen mode.

-- The Roslyn language server comes from the Nix profile (`nix profile add nixpkgs#roslyn-ls`).
-- The pack's Mason `omnisharp` package 404s, and OmniSharp v2 offers no unimported types.
local function without_omnisharp(_, opts)
  opts.ensure_installed = vim.tbl_filter(function(name) return name ~= "omnisharp" end, opts.ensure_installed or {})
end

---@type LazySpec
return {
  { "WhoIsSethDaniel/mason-tool-installer.nvim", optional = true, opts = without_omnisharp },
  { "mason-org/mason-lspconfig.nvim", optional = true, opts = without_omnisharp },
  {
    "AstroNvim/astrolsp",
    optional = true,
    ---@type AstroLSPOpts
    opts = {
      servers = { "roslyn_ls" }, -- not installed by Mason, so enable it by hand
      config = {
        roslyn_ls = {
          settings = {
            ["csharp|completion"] = {
              -- suggest types from namespaces not imported yet; accepting adds the `using`
              dotnet_show_completion_items_from_unimported_namespaces = true,
              dotnet_show_name_completion_suggestions = true,
              dotnet_provide_regex_completions = true,
            },
          },
        },
      },
      mappings = {
        n = {
          ["<A-CR>"] = {
            function() vim.lsp.buf.code_action() end,
            desc = "Code action (add missing using)",
            cond = "textDocument/codeAction",
          },
        },
        i = {
          ["<A-CR>"] = {
            function() vim.lsp.buf.code_action() end,
            desc = "Code action (add missing using)",
            cond = "textDocument/codeAction",
          },
        },
      },
    },
  },
}
