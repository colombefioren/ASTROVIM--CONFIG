return {
  "kylechui/nvim-surround",
  config = function(_, opts)
    require("nvim-surround").setup(opts)

    -- A mouse click or special key must cancel the surround. Inserted as the
    -- delimiter, its raw bytes are invalid UTF-8 and language servers drop the file.
    local input = require "nvim-surround.input"
    local get_char = input.get_char
    input.get_char = function()
      local char = get_char()
      if char and char:byte() == 0x80 then return nil end
      return char
    end
  end,
}
