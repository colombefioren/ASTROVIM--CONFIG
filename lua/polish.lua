-- lua/polish.lua
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    -- Only dark themes go transparent: a light theme needs its own background,
    -- or its dark text lands on the dark terminal.
    if vim.o.background == "dark" then
      for _, grp in ipairs { "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer" } do
        vim.api.nvim_set_hl(0, grp, { bg = "none" })
      end
    end

    -- CodeCompanion chat: soften the markdown role headers and separators into
    -- subtle chat labels instead of harsh `## Heading` styling.
    for _, grp in ipairs { "CodeCompanionChatHeader", "CodeCompanionChatTitle" } do
      pcall(vim.api.nvim_set_hl, 0, grp, { bold = true, fg = "#8a9199", bg = "none" })
    end
    pcall(vim.api.nvim_set_hl, 0, "CodeCompanionChatSeparator", { fg = "#2b3037", bg = "none" })
    pcall(vim.api.nvim_set_hl, 0, "CodeCompanionChatUser", { fg = "#4a9eff", bg = "none", bold = true })
    pcall(vim.api.nvim_set_hl, 0, "CodeCompanionChatLLM", { fg = "#8a9199", bg = "none", bold = true })
  end,
})

-- Clean winbar for the CodeCompanion chat buffer: hide the heirline breadcrumb
-- winbar and show a simple fixed title so the sidebar looks like a chat panel.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "codecompanion", "codecompanion_chat_input" },
  callback = function()
    vim.opt_local.winbar = "%= CodeCompanion %="
    vim.opt_local.statusline = ""
  end,
})

-- `nvim some/folder` keeps the shell's directory as cwd, so the file tree was
-- rooted there (often ~). Make the opened folder the working directory.
if vim.fn.argc() == 1 then
  local target = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
  if vim.fn.isdirectory(target) == 1 then vim.fn.chdir(target) end
end
