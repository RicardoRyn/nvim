if vim.g.vscode then
  return
end

require("utils.lazy").register({
  setup = function()
    require("showkeys").setup({
      maxkeys = 5,
      -- bottom-left, bottom-right, bottom-center, top-left, top-right, top-center
      position = "bottom-center",
    })
  end,
  keys = {
    { "n", "<leader>us", "<cmd>ShowkeysToggle<cr>", { desc = "Toggle screenkey" } },
  },
})

return M
