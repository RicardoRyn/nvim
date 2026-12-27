-- Actions based on the entry under the cursor.
local notify = require("utils.mini_nvim.mini_files.notify").notify

local M = {}

-- Returns the entry under the cursor if it has `field`, otherwise notifies.
local function cursor_entry(field, level)
  local entry = require("mini.files").get_fs_entry() or {}
  if not entry[field] then
    notify("Cursor is not on valid entry", level)
    return nil
  end
  return entry
end

local function yank(value)
  vim.fn.setreg(vim.v.register, value)
end

-- Set current working directory to entry's parent
function M.set_cwd()
  local entry = cursor_entry("path")
  if entry == nil then
    return
  end
  vim.fn.chdir(vim.fs.dirname(entry.path))
end

-- Open entry with system default application
function M.ui_open()
  local entry = cursor_entry("path", vim.log.levels.WARN)
  if entry == nil then
    return
  end
  local path = vim.fs.normalize(entry.path)
  if require("utils.system").is_win then
    os.execute('start "" "' .. path .. '"')
  else
    vim.ui.open(path)
  end
end

-- Copy absolute path
function M.yank_path()
  local entry = cursor_entry("path")
  if entry ~= nil then
    yank(vim.fs.normalize(entry.path))
  end
end

-- Copy directory path
function M.yank_dir()
  local entry = cursor_entry("path")
  if entry ~= nil then
    yank(vim.fs.normalize(vim.fs.dirname(entry.path)))
  end
end

-- Copy file name
function M.yank_fname()
  local entry = cursor_entry("name")
  if entry ~= nil then
    yank(entry.name)
  end
end

-- Copy file name without extension
function M.yank_fname_no_ext()
  local entry = cursor_entry("name")
  if entry ~= nil then
    yank(vim.fn.fnamemodify(entry.name, ":r"))
  end
end

-- Copy relative path
function M.yank_relpath()
  local entry = cursor_entry("path")
  if entry ~= nil then
    yank(vim.fn.fnamemodify(vim.fs.normalize(entry.path), ":."))
  end
end

return M
