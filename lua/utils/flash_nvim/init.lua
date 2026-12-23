-- Flash jump with pinyin input: xx then "nihao" labels 你好.
-- Everything else (prompt, highlights, operators, repeat) stays with flash.nvim.

local M = {}

---@param opts? Flash.State.Config
function M.jump(opts)
  local matcher = require("utils.flash_nvim.matcher")
  return require("flash").jump(vim.tbl_deep_extend("force", {
    matcher = matcher.matcher,
    labeler = matcher.labeler,
  }, opts or {}))
end

return M