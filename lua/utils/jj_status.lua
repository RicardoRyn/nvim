-- JJ status: asynchronously fetch and publish to buffer variables for statusline (e.g. heirline) to read
-- External interface:
--   vim.b.jj_status          { change_id, bookmarks, conflict, divergent, hidden, immutable, empty, description }
--   vim.b.jj_status_string   " abcd main ● description"
--   User JJStatusUpdated     triggered after status updated (this module will then redrawstatus)
local M = {}

-- Avoid jj process contention when Hunk.nvim or merge-tools.vimdiff triggers diff-related modes.
if require("utils.special_mode").is_active() then
  M.setup = function() end
  M.refresh = function() end
  return M
end

-- Separator which is unlikely to appear in descriptions.
local SEP = "␟"

local jj_args = {
  "jj",
  "log",
  "--revisions",
  "@",
  "--no-graph",
  "--limit",
  "1",
  "--template",
  -- Separate() will skip the empty fields in jj which causes an error.
  -- So use ++ to concatenate all fields unconditionally.
  [[change_id.shortest(4)
    ++ "␟" ++ bookmarks
    ++ "␟" ++ if(conflict, "1", "0")
    ++ "␟" ++ if(divergent, "1", "0")
    ++ "␟" ++ if(hidden, "1", "0")
    ++ "␟" ++ if(immutable, "1", "0")
    ++ "␟" ++ if(empty, "1", "0")
    ++ "␟" ++ coalesce(truncate_end(29, description.first_line(), "…"), "")]],
}

local async = vim.async
local is_exiting = false
local tasks = {}  -- root -> the asynchronous task which is running
local root_cache = {} -- dir -> root | false
local did_setup = false

local function get_root(bufnr)
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" then
    path = vim.uv.cwd()
  end
  local dir = vim.fs.dirname(path)
  if root_cache[dir] == nil then
    root_cache[dir] = vim.fs.root(path, ".jj") or false
  end
  return root_cache[dir] or nil
end

local function notify_status_updated()
  if is_exiting then
    return
  end
  vim.api.nvim_exec_autocmds("User", { pattern = "JJStatusUpdated" })
  if vim.api.nvim__redraw then
    vim.api.nvim__redraw({ statusline = true })
  else
    vim.cmd("redrawstatus")
  end
end

local function parse(stdout)
  local f = vim.split(vim.trim(stdout), SEP, { plain = true })
  local status = {
    change_id = f[1] or "",
    bookmarks = f[2] or "",
    conflict = f[3] == "1",
    divergent = f[4] == "1",
    hidden = f[5] == "1",
    immutable = f[6] == "1",
    empty = f[7] == "1",
    description = f[8] or "",
  }

  local parts = { status.change_id }
  if status.bookmarks ~= "" then
    parts[#parts + 1] = status.bookmarks
  end
  local symbols = (status.conflict and "💥" or "")
    .. (status.divergent and "🚧" or "")
    .. (status.hidden and "👻" or "")
    .. (status.immutable and "🔒" or "")
  if symbols ~= "" then
    parts[#parts + 1] = symbols
  end
  parts[#parts + 1] = status.empty and "○" or "●"
  if status.description ~= "" then
    parts[#parts + 1] = status.description
  end

  return status, " " .. table.concat(parts, " ")
end

--- All loaded buffers share a single status.
local function buffers_in_root(root)
  local out = {}
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(b) and get_root(b) == root then
      out[#out + 1] = b
    end
  end
  return out
end

local function publish(root, status, text)
  for _, b in ipairs(buffers_in_root(root)) do
    vim.b[b].jj_status = status
    vim.b[b].jj_status_string = text
  end
  notify_status_updated()
end

local function find_sibling_status(bufnr, root)
  for _, b in ipairs(buffers_in_root(root)) do
    if b ~= bufnr and vim.b[b].jj_status ~= nil then
      return vim.b[b].jj_status, vim.b[b].jj_status_string or ""
    end
  end
  return nil, nil
end

local function cancel_task(root)
  local task = tasks[root]
  tasks[root] = nil
  if task then
    task:close()
  end
end

local function request_refresh(root, skip_debounce)
  if is_exiting or not root then
    return
  end
  -- Only one request can be retained in the same workspace at a time
  cancel_task(root)
  local task = async.run(function()
    if not skip_debounce then
      async.sleep(100)
    end
    local ok, result = async.pawait(3, vim.system, jj_args, { cwd = root, text = true })
    return ok and result or nil
  end)
  tasks[root] = task
  task:on_complete(vim.schedule_wrap(function(err, result)
    if is_exiting or tasks[root] ~= task then
      return
    end
    tasks[root] = nil

    if not err and result and result.code == 0 then
      local status, text = parse(result.stdout)
      publish(root, status, text)
    else
      publish(root, {}, "")
    end
  end))
end

local function on_buf_enter(skip_debounce)
  local bufnr = vim.api.nvim_get_current_buf()
  local root = get_root(bufnr)

  if not root then
    if vim.b[bufnr].jj_status ~= nil then
      vim.b[bufnr].jj_status = nil
      vim.b[bufnr].jj_status_string = nil
      notify_status_updated()
    end
    return
  end

  -- Show existing status first to avoid a blank flash
  if vim.b[bufnr].jj_status == nil then
    local status, text = find_sibling_status(bufnr, root)
    vim.b[bufnr].jj_status = status or {}
    vim.b[bufnr].jj_status_string = text or ""
    notify_status_updated()
  end

  request_refresh(root, skip_debounce)
end

function M.setup()
  if did_setup then
    return
  end
  did_setup = true

  local augroup = vim.api.nvim_create_augroup("JJStatus", { clear = true })

  vim.api.nvim_create_autocmd("BufEnter", {
    group = augroup,
    callback = function()
      on_buf_enter(false)
    end,
  })

  vim.api.nvim_create_autocmd({ "BufWritePost", "FocusGained", "FileChangedShellPost" }, {
    group = augroup,
    callback = function()
      local root = get_root(vim.api.nvim_get_current_buf())
      if root then
        request_refresh(root, false)
      end
    end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = augroup,
    callback = function()
      is_exiting = true
      for root in pairs(tasks) do
        cancel_task(root)
      end
    end,
  })

  vim.schedule(function()
    on_buf_enter(true)
  end)
end

function M.refresh()
  local root = get_root(vim.api.nvim_get_current_buf())
  if root then
    request_refresh(root, false)
  end
end

return M
