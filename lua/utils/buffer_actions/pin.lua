local state_mod = require("utils.buffer_actions.state")
local utils = require("utils.buffer_actions.utils")

local M = {}

---Toggle pin on the current buffer.
function M.toggle_pin()
  local bufnr = vim.api.nvim_get_current_buf()
  if state_mod.pinned[bufnr] then
    state_mod.pinned[bufnr] = nil
    utils.notify("󰐄 Unpinned: " .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t"))
  else
    state_mod.pinned[bufnr] = true
    utils.notify("󰐃 Pinned: " .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t"))
  end
  vim.api.nvim_exec_autocmds("User", { pattern = "BufferOrderChanged", modeline = false })
end

---Whether a buffer is pinned.
---@param bufnr number
---@return boolean
function M.is_pinned(bufnr)
  return state_mod.pinned[bufnr] == true
end

return M
