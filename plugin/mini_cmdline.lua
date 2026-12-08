if vim.g.vscode then
  return
end

require("mini.misc").safely("now", function()
  require("mini.cmdline").setup({
    autocorrect = {
      enable = false,
    },
  })
  vim.opt.pumblend = 0 -- menu transparency
  vim.opt.pumheight = 10 -- max number of items in the popup menu
  vim.opt.pumborder = "single"
  vim.keymap.set("c", "<Up>", "<C-p>")
  vim.keymap.set("c", "<Down>", "<C-n>")
end)
