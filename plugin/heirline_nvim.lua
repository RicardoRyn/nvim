if vim.g.vscode then
  return
end

require("mini.misc").safely("event:BufEnter,BufWinEnter", function()
  local colors = require("utils.heirline.colors")
  local align = { provider = "%=" }
  local separator = { provider = "▏", hl = { fg = colors.gray, bg = colors.background } }
  local Statusline = require("utils.heirline.statusline")
  local Tabline = require("utils.heirline.tabline")

  require("heirline").setup({
    opts = {
      colors = colors,
    },
    statusline = {
      Statusline.vim_mode,
      { provider = " " },
      Statusline.work_dir.CurrentDir,
      Statusline.file_others,
      Statusline.file_name_block,
      Statusline.diff,
      align,
      Statusline.cmdline.MulticursorCount,
      Statusline.cmdline.MacroRec,
      Statusline.cmdline.SearchCount,
      Statusline.cmdline.SelectionCount,
      align,
      Statusline.ai,
      Statusline.dap_messages,
      Statusline.python_venv,
      Statusline.lsp.LSPActive,
      Statusline.diagnostics,
      Statusline.cursor_position.Ruler,
      Statusline.cursor_position.ScrollBar,
      Statusline.vcs,
    },
    tabline = {
      Tabline.tabline_offset,
      Tabline.tabpages,
      separator,
      Tabline.bufferline,
    },
  })

  local ba = require("utils.buffer_actions")

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { desc = desc })
  end

  -- Tabline/Bufferline actions
  map("<leader>td", "<Cmd>tabclose<CR>", "Tab delete")
  map("<leader>ts", "<Cmd>tab split<CR>", "Tab split")
  map("<leader>tn", "<Cmd>tabnew<CR>", "Tab new")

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
