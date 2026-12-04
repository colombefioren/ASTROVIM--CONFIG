-- Python diagnostics: one type checker, not four.
-- Mason auto-enables every installed language server, so basedpyright, pyrefly,
-- ty and ruff were all attaching to Python buffers and each reported its own
-- copy of every diagnostic. Keep basedpyright for type checking and ruff for
-- formatting only.

-- The activated virtualenv wins, then the nearest .venv/venv above the file or
-- project root, then whatever `python` is on PATH.
local function project_python(root)
  if vim.env.VIRTUAL_ENV then return vim.env.VIRTUAL_ENV .. "/bin/python" end
  for _, start in ipairs { vim.api.nvim_buf_get_name(0), root or vim.fn.getcwd() } do
    if start ~= "" then
      local found = vim.fs.find({ ".venv", "venv" }, { path = start, upward = true, type = "directory" })[1]
      if found and vim.fn.executable(found .. "/bin/python") == 1 then return found .. "/bin/python" end
    end
  end
  return vim.fn.exepath "python"
end

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    handlers = {
      pyrefly = false,
      ty = false,
    },
    config = {
      ruff = {
        init_options = {
          settings = {
            lint = { enable = false },
          },
        },
      },
      basedpyright = {
        -- without this the server only saw the system python, so packages in the
        -- project's virtualenv were "missing" and never offered as auto-imports
        before_init = function(_, c)
          -- mutate in place: the client already holds a reference to this table
          c.settings = c.settings or {}
          c.settings.python = c.settings.python or {}
          c.settings.python.pythonPath = project_python(c.root_dir)
        end,
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "basic",
              diagnosticSeverityOverrides = {
                -- LeetCode-style snippets reference classes (ListNode, TreeNode)
                -- that only exist in the judge. Keep it visible, not an error.
                reportUndefinedVariable = "warning",
                reportMissingImports = "warning",
                reportAttributeAccessIssue = "warning",
                reportArgumentType = "warning",
                reportCallIssue = "warning",
                reportIndexIssue = "warning",
                reportOperatorIssue = "warning",
                reportReturnType = "warning",
              },
            },
          },
        },
      },
    },
  },
}
