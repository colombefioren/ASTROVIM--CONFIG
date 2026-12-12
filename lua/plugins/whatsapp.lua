return {
  {
    "dwmkerr/whatsapp.nvim",
    build = "make build",
    cmd = "WhatsApp",
    keys = {
      { "<leader>wa", "<cmd>WhatsApp<CR>", desc = "WhatsApp" },
    },
    config = function()
      vim.opt.rtp:append(vim.fn.stdpath "data" .. "/lazy/whatsapp.nvim/dist")
      require("whatsapp").setup()
    end,
  },
}