local utils = require("utils.buffer_actions.utils")

local M = {}

---Toggle pin on the current buffer.
function M.toggle_pin()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.b[bufnr].buffer_actions_pinned then
    vim.b[bufnr].buffer_actions_pinned = nil
    utils.notify("󰐄 Unpinned: " .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t"))
  else
    vim.b[bufnr].buffer_actions_pinned = true
    utils.notify("󰐃 Pinned: " .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t"))
  end
  vim.api.nvim_exec_autocmds("User", { pattern = "BufferOrderChanged", modeline = false })
end

---Whether a buffer is pinned.
---@param bufnr number
---@return boolean
function M.is_pinned(bufnr)
  return vim.b[bufnr].buffer_actions_pinned == true
end

return M
