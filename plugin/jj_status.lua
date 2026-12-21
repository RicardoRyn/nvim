if vim.g.vscode then
  return
end

require("mini.misc").safely("later", function()
  require("utils.jj_status").setup()
end)
