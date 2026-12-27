-- Dotfile visibility.
local M = {}

-- Session-local state. A new explorer reads the global config, so it must not
-- survive closing the explorer (see `M.reset`).
local show = false

local function filter_show()
  return true
end

-- Filter for hiding dot files
function M.filter_hide(fs_entry)
  return not vim.startswith(fs_entry.name, ".")
end

function M.toggle()
  local MiniFiles = require("mini.files")
  show = not show
  MiniFiles.refresh({ content = { filter = show and filter_show or M.filter_hide } })
end

function M.reset()
  show = false
end

return M
