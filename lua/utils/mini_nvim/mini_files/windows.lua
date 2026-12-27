-- Explorer windows: target window splits and preview.
local M = {}

function M.map_split(buf_id, lhs, direction)
  local rhs = function()
    local MiniFiles = require("mini.files")
    local cur_target = MiniFiles.get_explorer_state().target_window
    local new_target = vim.api.nvim_win_call(cur_target, function()
      vim.cmd(direction .. " split")
      return vim.api.nvim_get_current_win()
    end)
    MiniFiles.set_target_window(new_target)
  end
  local desc = "Split " .. direction
  vim.keymap.set("n", lhs, rhs, { buffer = buf_id, desc = desc })
end

function M.toggle_preview()
  local MiniFiles = require("mini.files")
  MiniFiles.config.windows.preview = not MiniFiles.config.windows.preview
  MiniFiles.refresh({ windows = {
    preview = MiniFiles.config.windows.preview,
    width_preview = require("utils.system").distro == "archlinux" and 80 or 120,
  } })
end

return M
