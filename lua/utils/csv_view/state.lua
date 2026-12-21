-- csv_view 的极简状态层：不 require 任何重模块，供启动期钩子和全局 toggle 复用。
local M = {}

---缓冲区是否看起来像 CSV/TSV。
---注意不能用 filetype 缓存值，snacks.bigfile 会把 ft 改成 bigfile，所以这里始终按内容重新匹配。
function M.is_csv_like(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end
  local ft = vim.filetype.match({ buf = bufnr })
  return ft == "csv" or ft == "tsv"
end

---@return boolean
function M.is_enabled(bufnr)
  return vim.b[bufnr or vim.api.nvim_get_current_buf()].csv_view_enabled == true
end

---@param state boolean
function M.set_enabled(bufnr, state)
  vim.b[bufnr or vim.api.nvim_get_current_buf()].csv_view_enabled = state and true or false
end

return M
