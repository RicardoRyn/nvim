vim.keymap.set("n", "<leader>lm", function()
  require("mini.splitjoin").toggle()
end, {
  desc = "Split/Join",
  noremap = true,
  silent = true,
})
