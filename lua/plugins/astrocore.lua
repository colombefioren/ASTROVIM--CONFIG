-- AstroCore: vim options, keymaps and autocommands.
-- See `:h astrocore` for the full option list.

-- Debounced autosave. Writes without running format-on-save: formatting on
-- every InsertLeave blocked the editor for the whole formatter run. Explicit
-- saves (<C-s>, <Leader>w, :w) still format.
local autosave_timers = {}
local function autosave(bufnr)
  if autosave_timers[bufnr] then autosave_timers[bufnr]:stop() end
  autosave_timers[bufnr] = vim.defer_fn(function()
    autosave_timers[bufnr] = nil
    if not vim.api.nvim_buf_is_valid(bufnr) then return end
    local bo = vim.bo[bufnr]
    if not bo.modified or bo.buftype ~= "" or bo.readonly or not bo.modifiable then return end
    if vim.api.nvim_buf_get_name(bufnr) == "" then return end
    if vim.api.nvim_get_mode().mode:match "^i" then return end
    vim.api.nvim_buf_call(bufnr, function()
      local previous = vim.b[bufnr].autoformat
      vim.b[bufnr].autoformat = false
      vim.cmd "silent! update"
      vim.b[bufnr].autoformat = previous
    end)
  end, 800)
end

-- AstroNvim keeps "the current buffer" when closing the others. With the cursor in
-- the file tree or a terminal that is not a file, so every file got closed.
local function close_other_files()
  local function is_file(win) return win ~= 0 and vim.tbl_contains(vim.t.bufs, vim.api.nvim_win_get_buf(win)) end
  local candidates = { vim.api.nvim_get_current_win(), vim.fn.win_getid(vim.fn.winnr "#") }
  vim.list_extend(candidates, vim.api.nvim_tabpage_list_wins(0))
  for _, win in ipairs(candidates) do
    if is_file(win) then
      vim.api.nvim_set_current_win(win)
      require("astrocore.buffer").close_all(true)
      return
    end
  end
  vim.notify("No open file to keep", vim.log.levels.WARN)
end

-- Zen mode is a fullscreen float, so terminal splits opened while it is on end up
-- hidden behind it. In zen mode terminals open as floats above it instead.
local function zen_open()
  local ok, snacks = pcall(require, "snacks")
  return ok and snacks.zen.win ~= nil and snacks.zen.win:valid()
end

local function toggle_terminal()
  local count = vim.v.count
  vim.cmd((count > 0 and count or "") .. "ToggleTerm" .. (zen_open() and " direction=float" or ""))
end

-- Move to the next window. In zen mode switch between the zen window and the terminal
-- instead, since the windows underneath are hidden.
local switch_window
function switch_window()
  -- leave insert/terminal mode first, then move once that has taken effect
  if vim.fn.mode():match "^[it]" then
    vim.cmd "stopinsert"
    vim.schedule(switch_window)
    return
  end
  if not zen_open() then
    vim.cmd "wincmd w"
    return
  end
  -- A floating terminal closes when it loses focus, so jumping to the file hides it
  -- and jumping back reopens it.
  if vim.bo.buftype == "terminal" then
    vim.api.nvim_set_current_win(require("snacks").zen.win.win)
  else
    toggle_terminal()
  end
end

---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    options = {
      opt = {
        scrolloff = 8, -- keep context visible above and below the cursor
        sidescrolloff = 8,
      },
    },
    diagnostics = {
      virtual_text = { prefix = "●", spacing = 4 },
      float = { border = "rounded", source = true },
      severity_sort = true,
    },
    -- never move the working directory behind my back (the file tree follows it)
    rooter = { enabled = false },
    mappings = {
      -- Delete never touches the clipboard. `y` copies, `X` cuts, `d`/`c`/`x` just remove.
      t = {
        -- resize the terminal split without leaving terminal mode
        ["<C-Up>"] = { function() require("smart-splits").resize_up() end, desc = "Resize split up (taller terminal)" },
        ["<C-Down>"] = {
          function() require("smart-splits").resize_down() end,
          desc = "Resize split down (shorter terminal)",
        },
        ["<A-w>"] = { switch_window, desc = "Switch to the other window" },
        ["<F7>"] = { toggle_terminal, desc = "Toggle terminal" },
        ["<C-'>"] = { toggle_terminal, desc = "Toggle terminal" },
      },
      n = {
        ["<Leader>bc"] = { close_other_files, desc = "Close all other files" },
        ["<A-w>"] = { switch_window, desc = "Switch to the other window" },
        ["<F7>"] = { toggle_terminal, desc = "Toggle terminal" },
        ["<C-'>"] = { toggle_terminal, desc = "Toggle terminal" },
        ["<A-o>"] = { "]<Space>", remap = true, desc = "Empty line below" },
        ["<A-O>"] = { "[<Space>", remap = true, desc = "Empty line above" },
        ["d"] = { '"_d', desc = "Delete (keep clipboard)" },
        ["dd"] = { '"_dd', desc = "Delete line (keep clipboard)" },
        ["D"] = { '"_D', desc = "Delete to end of line (keep clipboard)" },
        ["c"] = { '"_c', desc = "Change (keep clipboard)" },
        ["cc"] = { '"_cc', desc = "Change line (keep clipboard)" },
        ["C"] = { '"_C', desc = "Change to end of line (keep clipboard)" },
        ["x"] = { '"_x', desc = "Delete char (keep clipboard)" },
        ["X"] = { "d", desc = "Cut to clipboard" },
        ["XX"] = { "dd", desc = "Cut line to clipboard" },

        -- Fast motion / editing
        ["H"] = { "^", desc = "Start of line" },
        ["L"] = { "$", desc = "End of line" },
        ["U"] = { "<C-r>", desc = "Redo" },
        ["<C-z>"] = { "u", desc = "Undo" },
        ["<C-y>"] = { "<C-r>", desc = "Redo" },
        ["<Leader>a"] = { "ggVG", desc = "Select all" },
        ["<C-e>"] = { "A", desc = "End of line and insert" },
        ["<C-a>"] = { "I", desc = "Start of line and insert" },
        ["<Esc>"] = { "<Cmd>nohlsearch<CR><Esc>", desc = "Clear search highlight" },
        ["<C-g>"] = {
          function()
            vim.ui.input({ prompt = "Go to line: " }, function(line)
              if line and line:match "^%d+$" then vim.cmd(line) end
            end)
          end,
          desc = "Go to line",
        },
        ["<C-/>"] = { "gcc", remap = true, desc = "Toggle comment" },
        ["<C-_>"] = { "gcc", remap = true, desc = "Toggle comment" },
        ["<A-J>"] = { "<Cmd>t.<CR>", desc = "Duplicate line down" },
        ["<A-K>"] = { "<Cmd>t.-1<CR>", desc = "Duplicate line up" },
        ["<A-Down>"] = { "<Cmd>m .+1<CR>==", desc = "Move line down" },
        ["<A-Up>"] = { "<Cmd>m .-2<CR>==", desc = "Move line up" },
        ["<A-j>"] = { "<Cmd>m .+1<CR>==", desc = "Move line down" },
        ["<A-k>"] = { "<Cmd>m .-2<CR>==", desc = "Move line up" },

        -- Buffers
        ["<Tab>"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
        ["<S-Tab>"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },
        ["<Leader><Leader>"] = { function() require("snacks").picker.buffers() end, desc = "Pick buffer" },
        ["<BS>"] = { "<C-^>", desc = "Last buffer" },
      },
      i = {
        ["<A-w>"] = { switch_window, desc = "Switch to the other window" },
        ["<F7>"] = {
          function()
            vim.cmd "stopinsert"
            toggle_terminal()
          end,
          desc = "Toggle terminal",
        },
        ["<C-'>"] = {
          function()
            vim.cmd "stopinsert"
            toggle_terminal()
          end,
          desc = "Toggle terminal",
        },
        ["<A-o>"] = { "<C-o>]<Space>", remap = true, desc = "Empty line below" },
        ["<A-O>"] = { "<C-o>[<Space>", remap = true, desc = "Empty line above" },
        -- Stay in insert mode for the common jumps
        ["<C-c>"] = { "<Esc>", desc = "Leave insert mode" },
        ["<C-e>"] = { "<End>", desc = "End of line" },
        ["<C-a>"] = { "<Home>", desc = "Start of line" },
        ["<C-f>"] = { "<Right>", desc = "Forward one char (skip closing pair)" },
        ["<C-b>"] = { "<Left>", desc = "Back one char" },
        ["<C-BS>"] = { "<C-w>", desc = "Delete word before cursor" },
        ["<C-h>"] = { "<C-w>", desc = "Delete word before cursor" },
        ["<C-Del>"] = { "<C-o>dw", desc = "Delete word after cursor" },
        ["<C-z>"] = { "<C-o>u", desc = "Undo" },
        ["<C-y>"] = { "<C-o><C-r>", desc = "Redo" },
        ["<C-s>"] = { "<Esc><Cmd>w!<CR>", desc = "Save and leave insert mode" },
        ["<C-/>"] = { "<C-o>gcc", remap = true, desc = "Toggle comment" },
        ["<C-_>"] = { "<C-o>gcc", remap = true, desc = "Toggle comment" },
        ["<A-J>"] = { "<Cmd>t.<CR>", desc = "Duplicate line down" },
        ["<A-K>"] = { "<Cmd>t.-1<CR>", desc = "Duplicate line up" },
        ["<A-Down>"] = { "<Cmd>m .+1<CR><C-o>==", desc = "Move line down" },
        ["<A-Up>"] = { "<Cmd>m .-2<CR><C-o>==", desc = "Move line up" },
        ["<A-j>"] = { "<Cmd>m .+1<CR><C-o>==", desc = "Move line down" },
        ["<A-k>"] = { "<Cmd>m .-2<CR><C-o>==", desc = "Move line up" },
      },
      x = {
        ["<A-w>"] = { switch_window, desc = "Switch to the other window" },
        -- Shift is often still held right after `V`: without these, `K` ran a
        -- manual lookup on the selection and `J` joined the selected lines
        ["J"] = { "j", desc = "Extend selection down" },
        ["K"] = { "k", desc = "Extend selection up" },
        ["d"] = { '"_d', desc = "Delete (keep clipboard)" },
        ["D"] = { '"_D', desc = "Delete lines (keep clipboard)" },
        ["c"] = { '"_c', desc = "Change (keep clipboard)" },
        ["x"] = { '"_x', desc = "Delete (keep clipboard)" },
        ["X"] = { "d", desc = "Cut to clipboard" },
        ["p"] = { "P", desc = "Paste over selection (keep clipboard)" },
        ["H"] = { "^", desc = "Start of line" },
        ["L"] = { "$", desc = "End of line" },
        ["<C-/>"] = { "gc", remap = true, desc = "Toggle comment" },
        ["<C-_>"] = { "gc", remap = true, desc = "Toggle comment" },
        ["<A-Down>"] = { ":m '>+1<CR>gv=gv", desc = "Move selection down" },
        ["<A-Up>"] = { ":m '<-2<CR>gv=gv", desc = "Move selection up" },
        ["<A-j>"] = { ":m '>+1<CR>gv=gv", desc = "Move selection down" },
        ["<A-k>"] = { ":m '<-2<CR>gv=gv", desc = "Move selection up" },
      },
      o = {
        -- Pausing after `y`, `d` or `c` made the following `s` start a flash jump
        -- instead of a surround command. Restart the surround command in that case.
        ["s"] = {
          function()
            local operator = vim.v.operator
            if operator == "y" or operator == "d" or operator == "c" then return "<Esc>" .. operator .. "s" end
            return "<Cmd>lua require('flash').jump()<CR>"
          end,
          expr = true,
          remap = true,
          desc = "Surround after y/d/c, otherwise flash jump",
        },
        ["H"] = { "^", desc = "Start of line" },
        ["L"] = { "$", desc = "End of line" },
      },
    },
    autocmds = {
      cpp_indent = {
        {
          event = "FileType",
          pattern = { "c", "cpp" },
          desc = "Keep labels at the prevailing indent so typing `:` never dedents the line",
          callback = function() vim.opt_local.cinoptions:append "L0" end,
        },
      },
      autosave = {
        {
          event = { "InsertLeave", "TextChanged" },
          desc = "Autosave after edits settle, without formatting",
          callback = function(args) autosave(args.buf) end,
        },
      },
    },
  },
}
