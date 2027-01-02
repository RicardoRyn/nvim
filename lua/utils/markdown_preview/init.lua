-- Preview the current Markdown file in a Rex pane: one press opens it, the next closes it
local M = {}

local async = vim.async
local config = require("utils.markdown_preview.config").defaults
local rex = require("utils.markdown_preview.rex")

-- A block label in rex is at most 128 characters
local LABEL_MAX = 128

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "markdown_preview" })
end

--- The preview block's label is the file's absolute path, or its hash when too long
local function label_for(path)
  if #path <= LABEL_MAX then
    return path
  end
  return "md:" .. vim.fn.sha256(path):sub(1, 16)
end

local function in_rex()
  return vim.env.REX_BLOCK ~= nil
    or vim.env.REX_SESSION ~= nil
    or vim.env.TERM_PROGRAM == "rex"
    or vim.env.REX_SERVER ~= nil
end

--- Path of the file on disk for the current buffer, or nil when there is none
local function current_file()
  if vim.bo.buftype ~= "" then
    return nil
  end
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    return nil
  end
  return path
end

local function find_preview(blocks, label)
  for _, block in ipairs(blocks) do
    if block.flavor == rex.FLAVOR and block.label == label then
      return block
    end
  end
  return nil
end

--- Inside the async task: close the preview of this file if one exists, else open one
local function toggle_in_rex(rex_bin, path)
  local label = label_for(path)
  local blocks, err = rex.list_blocks(rex_bin)
  if not blocks then
    notify(err, vim.log.levels.ERROR)
    return
  end

  local existing = find_preview(blocks, label)
  local failure
  if existing then
    _, failure = rex.close_block(rex_bin, existing.block_id)
  else
    _, failure = rex.open_preview(rex_bin, path, {
      split = config.split,
      ratio = config.ratio,
      focus = config.focus,
      label = label,
    })
  end
  if failure then
    notify(failure, vim.log.levels.ERROR)
  end
end

--- Open or close the Rex preview pane for the current file
function M.toggle()
  local path = current_file()
  if not path then
    notify("This buffer has no file path", vim.log.levels.WARN)
    return
  end
  if not in_rex() then
    notify("Not inside a Rex session", vim.log.levels.WARN)
    return
  end
  if vim.uv.fs_stat(path) == nil then
    notify("File is not on disk yet: " .. path, vim.log.levels.WARN)
    return
  end
  local rex_bin = rex.find()
  if not rex_bin then
    notify("rex command not found", vim.log.levels.ERROR)
    return
  end
  async.run(function()
    local ok, err = pcall(toggle_in_rex, rex_bin, path)
    if not ok then
      notify(tostring(err), vim.log.levels.ERROR)
    end
  end)
end

return M
