-- jj status shown as virtual text on the right of each entry. Directories
-- without a status of their own get "+" when something deeper inside changed.
local notify = require("utils.mini_nvim.mini_files.notify").notify

local M = {}

local jj_ns = vim.api.nvim_create_namespace("mini_files_jj_status")
local enabled = vim.fn.executable("jj") == 1
local requests = {}
local root_cache = {}

local signs = {
  A = { "A", "DiagnosticOk" },
  M = { "M", "DiagnosticWarn" },
  D = { "D", "DiagnosticError" },
  R = { "R", "DiagnosticWarn" },
  C = { "C", "DiagnosticError" },
  ["?"] = { "?", "DiagnosticHint" },
}
local nested_sign = { "+", "DiagnosticInfo" }

-- Directory buffers are named `minifiles://<buf_id>/<path>` by mini.files.
local function buffer_path(buf_id)
  if not vim.api.nvim_buf_is_valid(buf_id) then
    return nil
  end
  local path = vim.api.nvim_buf_get_name(buf_id):match("^minifiles://%d+/(.+)$")
  if path == nil or path:sub(-1) == "\0" or vim.fn.isdirectory(path) ~= 1 then
    return nil
  end
  return path
end

-- Avoid spawning jj outside repositories. Cached per directory.
local function repo_root(path)
  if root_cache[path] == nil then
    root_cache[path] = vim.fs.root(path, ".jj") or false
  end
  return root_cache[path] or nil
end

-- `jj status` prints paths relative to the directory it runs in.
local function parse_status(output)
  local direct, nested = {}, {}
  for line in output:gmatch("[^\r\n]+") do
    local status, path = line:match("^([MADRC?]) (.+)$")
    if status ~= nil then
      if not path:find("/") then
        direct[path] = status
      elseif not path:match("^%.%.") then
        local dir = path:match("^([^/]+)/")
        if dir ~= nil then
          nested[dir] = true
        end
      end
    end
  end
  return direct, nested
end

local function apply_marks(buf_id, direct, nested)
  local MiniFiles = require("mini.files")
  vim.api.nvim_buf_clear_namespace(buf_id, jj_ns, 0, -1)
  for line = 1, vim.api.nvim_buf_line_count(buf_id) do
    local entry = MiniFiles.get_fs_entry(buf_id, line)
    if entry ~= nil then
      local sign = signs[direct[entry.name]]
      if sign == nil and entry.fs_type == "directory" and nested[entry.name] then
        sign = nested_sign
      end
      if sign ~= nil then
        vim.api.nvim_buf_set_extmark(buf_id, jj_ns, line - 1, 0, {
          virt_text = { { sign[1] .. " ", sign[2] } },
          virt_text_pos = "right_align",
        })
      end
    end
  end
end

local function clear_marks(buf_id)
  if vim.api.nvim_buf_is_valid(buf_id) then
    vim.api.nvim_buf_clear_namespace(buf_id, jj_ns, 0, -1)
  end
end

--- Recompute jj status for one directory buffer (called on MiniFilesBufferUpdate).
function M.update(buf_id)
  if not enabled then
    return
  end
  local path = buffer_path(buf_id)
  if path == nil or repo_root(path) == nil then
    return
  end

  requests[buf_id] = (requests[buf_id] or 0) + 1
  local request = requests[buf_id]
  vim.system({ "jj", "--no-pager", "--color=never", "status" }, { cwd = path, text = true }, function(result)
    if result.code ~= 0 then
      return
    end
    local direct, nested = parse_status(result.stdout or "")
    vim.schedule(function()
      -- Drop stale answers: buffer updated again, closed, or status turned off.
      if not enabled or requests[buf_id] ~= request or buffer_path(buf_id) ~= path then
        return
      end
      apply_marks(buf_id, direct, nested)
    end)
  end)
end

local function refresh()
  local state = require("mini.files").get_explorer_state()
  if state == nil then
    return
  end
  local seen = {}
  for _, window in ipairs(state.windows) do
    if vim.api.nvim_win_is_valid(window.win_id) then
      local buf_id = vim.api.nvim_win_get_buf(window.win_id)
      if not seen[buf_id] then
        seen[buf_id] = true
        M.update(buf_id)
      end
    end
  end
end

function M.toggle()
  if vim.fn.executable("jj") ~= 1 then
    return notify("jj executable not found", vim.log.levels.WARN)
  end
  enabled = not enabled
  if enabled then
    refresh()
  else
    for _, buf_id in ipairs(vim.api.nvim_list_bufs()) do
      clear_marks(buf_id)
    end
  end
  notify("jj status: " .. (enabled and "enabled" or "disabled"))
end

return M
