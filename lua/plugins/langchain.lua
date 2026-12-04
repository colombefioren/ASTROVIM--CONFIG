-- LangChain auto-imports: from ty's completions keep only the suggestions that
-- add a LangChain/LangGraph import (everything else already comes from
-- basedpyright), preferring `langchain_core` over the `langchain` re-export.

local function import_line(item)
  local edit = item.additionalTextEdits and item.additionalTextEdits[1]
  return edit and edit.newText or ""
end

local function filter(_, items)
  local in_core = {}
  for _, item in ipairs(items) do
    if item.client_name == "ty" and import_line(item):match "langchain_core" then in_core[item.label] = true end
  end

  return vim.tbl_filter(function(item)
    if item.client_name ~= "ty" then return true end
    local line = import_line(item)
    if not (line:match "from langchain" or line:match "from langgraph") then return false end
    if line:match "langchain_core" then
      item.score_offset = (item.score_offset or 0) + 10
      return true
    end
    return not in_core[item.label]
  end, items)
end

---@type LazySpec
return {
  "saghen/blink.cmp",
  opts = {
    sources = {
      providers = {
        lsp = { transform_items = filter },
      },
    },
  },
}
