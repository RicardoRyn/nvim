---@class util.special_mode
local M = {}

-- jj can launch a temporary Neovim in the project's working directory.
-- Hunk or vimdiff owns its buffers and layout, so skip the workspace tabline,
-- mappings and session handling to avoid overwriting the regular project session.
-- Background jj queries can also contend with the command waiting for this editor.

---Detect the launch command, not a diff window opened during normal editing.
---@return boolean
function M.is_active()
  for _, arg in ipairs(vim.v.argv) do
    if arg:match("DiffEditor") or arg:match("MergeEditor") or arg:match("wincmd J") then
      return true
    end
  end
  return false
end

return M
