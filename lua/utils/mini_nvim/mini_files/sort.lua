-- Sorting: `gs` followed by a single key switches `content.sort` for the current
-- session. Custom sorts keep directories first and fall back to a name comparison.
local notify = require("utils.mini_nvim.mini_files.notify").notify

local M = {}

local function name_less(a, b)
  local a_lower, b_lower = a.name:lower(), b.name:lower()
  if a_lower ~= b_lower then
    return a_lower < b_lower
  end
  return a.name < b.name
end

-- `compare(a, b, stat_a, stat_b)` returns true/false, or nil on a tie.
local function make_sort(compare)
  return function(fs_entries)
    local stats = {}
    for _, entry in ipairs(fs_entries) do
      stats[entry.path] = vim.uv.fs_stat(entry.path) or {}
    end
    table.sort(fs_entries, function(a, b)
      if (a.fs_type == "directory") ~= (b.fs_type == "directory") then
        return a.fs_type == "directory"
      end
      local result = compare(a, b, stats[a.path], stats[b.path])
      if result ~= nil then
        return result
      end
      return name_less(a, b)
    end)
    return fs_entries
  end
end

local function newer_first(_, _, stat_a, stat_b)
  local a_time, b_time = stat_a.mtime, stat_b.mtime
  if a_time == nil or b_time == nil then
    return nil
  end
  if a_time.sec ~= b_time.sec then
    return a_time.sec > b_time.sec
  end
  if a_time.nsec ~= b_time.nsec then
    return a_time.nsec > b_time.nsec
  end
  return nil
end

local function bigger_first(_, _, stat_a, stat_b)
  local a_size, b_size = stat_a.size or 0, stat_b.size or 0
  if a_size == b_size then
    return nil
  end
  return a_size > b_size
end

local function by_extension(a, b)
  local a_ext = (a.name:match("%.([^%.]+)$") or ""):lower()
  local b_ext = (b.name:match("%.([^%.]+)$") or ""):lower()
  if a_ext == b_ext then
    return nil
  end
  return a_ext < b_ext
end

local sort_modes = {
  d = {
    desc = "default (directories first, by name)",
    sort = function(fs_entries)
      return require("mini.files").default_sort(fs_entries)
    end,
  },
  m = { desc = "modification time (newest first)", sort = make_sort(newer_first) },
  s = { desc = "size (largest first)", sort = make_sort(bigger_first) },
  e = { desc = "extension (then by name)", sort = make_sort(by_extension) },
}

function M.choose_sort()
  local char = vim.fn.getcharstr()
  if char == "" or char == "\27" then
    return
  end
  local mode = sort_modes[char]
  if mode == nil then
    return notify(
      'Unknown sort key. Use "d" (default), "m" (mtime), "s" (size) or "e" (extension)',
      vim.log.levels.WARN
    )
  end
  require("mini.files").refresh({ content = { sort = mode.sort } })
  notify("sort: " .. mode.desc)
end

return M
