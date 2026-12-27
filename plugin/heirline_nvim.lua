if vim.g.vscode then
  return
end

require("mini.misc").safely("event:BufEnter,BufWinEnter", function()
  local colors = require("utils.heirline.colors")
  local align = { provider = "%=" }
  local Statusline = require("utils.heirline.statusline")

  local config = {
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
  }

  if require("utils.special_mode").is_active() then
    vim.o.showtabline = 0
  else
    local Tabline = require("utils.heirline.tabline")
    vim.o.showtabline = 2
    config.tabline = { Tabline.tabline_offset, Tabline.tabpages, Tabline.bufferline }
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("HeirlineBufferline", { clear = true }),
      pattern = "BufferOrderChanged",
      command = "redrawtabline",
    })
  end

  require("heirline").setup(config)
end)
