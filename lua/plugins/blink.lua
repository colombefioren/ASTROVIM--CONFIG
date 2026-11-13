-- Completion keymap tweaks.
-- blink.cmp binds <C-e> to "hide" and only falls through to the end-of-line
-- mapping when no menu is open. While typing the menu is almost always open,
-- so <C-e> just closed it. Hide the menu *and* keep going to the fallback.

---@type LazySpec
return {
  "saghen/blink.cmp",
  opts = {
    keymap = {
      ["<C-e>"] = {
        function(cmp)
          if cmp.is_visible() then cmp.hide() end
          return false -- not handled: run the next command (fallback -> <End>)
        end,
        "fallback",
      },
    },
  },
}
