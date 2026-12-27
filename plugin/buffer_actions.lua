if vim.g.vscode or require("utils.special_mode").is_active() then
  return
end

require("mini.misc").safely("event:BufEnter,BufWinEnter", function()
  local ba = require("utils.buffer_actions")
  ba.setup()

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { desc = desc })
  end

  map("<S-h>", function() ba.cycle(-1) end, "Buffer prev")
  map("<S-l>", function() ba.cycle(1) end, "Buffer next")

  map("<leader>bd", ba.close_current, "Buffer delete")
  map("<leader>ba", ba.close_all, "Buffer delete all")
  map("<leader>bo", ba.close_others, "Buffer delete others")
  map("<leader>bb", ba.pick_close, "Buffer delete pick")
  map("<leader>bl", function() ba.close_in_direction("left") end, "Buffer delete left")
  map("<leader>br", function() ba.close_in_direction("right") end, "Buffer delete right")
  map("<leader>bp", ba.toggle_pin, "Buffer pin toggle")

  map("<leader>b<", function() ba.move(-1) end, "Buffer move left")
  map("<leader>b>", function() ba.move(1) end, "Buffer move right")
  map("<b", function() ba.move(-1, vim.v.count1) end, "Move current buffer to left")
  map(">b", function() ba.move(1, vim.v.count1) end, "Move current buffer to right")
end)
