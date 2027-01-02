if vim.g.vscode then
  return
end

vim.keymap.set("n", "<leader>um", function()
  require("utils.markdown_preview").toggle()
end, { buffer = 0, desc = "Markdown preview in Rex pane" })
