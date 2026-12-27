if vim.g.vscode or require("utils.special_mode").is_active() then
  return
end

require("mini.misc").safely("event:BufEnter,BufWinEnter", function()
  local ta = require("utils.tab_actions")
  ta.setup()

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { desc = desc })
  end

  map("<leader>td", "<Cmd>tabclose<CR>", "Tab delete")
  map("<leader>ts", "<Cmd>tab split<CR>", "Tab split")
  map("<leader>tn", "<Cmd>tabnew<CR>", "Tab new")
  map("<leader>tr", ta.rename, "Tab rename")
end)
