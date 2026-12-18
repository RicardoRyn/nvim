if vim.g.vscode then
  return
end

require("mini.misc").safely("event:CmdlineEnter", function()
  require("tiny-cmdline").setup({
    position = {
      x = "50%",
      y = "30%",
    },
    native_types = {},
  })
end)
