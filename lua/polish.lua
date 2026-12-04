-- lua/polish.lua
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    for _, grp in ipairs { "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer" } do
      vim.api.nvim_set_hl(0, grp, { bg = "none" })
    end
  end,
})

-- `nvim some/folder` keeps the shell's directory as cwd, so the file tree was
-- rooted there (often ~). Make the opened folder the working directory.
if vim.fn.argc() == 1 then
  local target = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
  if vim.fn.isdirectory(target) == 1 then vim.fn.chdir(target) end
end
