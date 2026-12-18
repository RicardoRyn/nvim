if vim.g.vscode then
  return
end

local is_rex = vim.env.TERM_PROGRAM == "rex" or vim.env.REX_SERVER ~= nil

if not is_rex then
  vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Navigate Left", remap = true })
  vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Navigate Down", remap = true })
  vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Navigate Up", remap = true })
  vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Navigate Right", remap = true })
  return
end

require("mini.misc").safely("later", function()
  require("rex-navigator").setup()
end)
