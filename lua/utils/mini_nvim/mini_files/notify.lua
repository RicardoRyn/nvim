local M = {}

--- Notify with the "mini.files" title.
function M.notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "mini.files" })
end

return M
