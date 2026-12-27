local utils = require("utils.buffer_actions.utils")

local M = {}

-- Tab variables return copies. Always write the whole list back after a change.
local function read_order(tab)
  return vim.t[tab].buffer_actions_order or {}
end

local function write_order(tab, list)
  vim.t[tab].buffer_actions_order = list
end

local function notify_changed()
  vim.api.nvim_exec_autocmds("User", { pattern = "BufferOrderChanged", modeline = false })
end

local function is_listed(bufnr)
  return vim.api.nvim_buf_is_valid(bufnr) and vim.fn.buflisted(bufnr) == 1
end

local function visible_buffers(tab)
  local list, seen = {}, {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
    local bufnr = vim.api.nvim_win_get_buf(win)
    if not seen[bufnr] and is_listed(bufnr) then
      seen[bufnr] = true
      list[#list + 1] = bufnr
    end
  end
  return list
end

local function index_of(list, bufnr)
  for i, buf in ipairs(list) do
    if buf == bufnr then
      return i
    end
  end
end

---@return number[]
function M.get_buffer_order()
  return read_order(0)
end

---Prefer the previous buffer, then the next, then an empty buffer.
function M.pick_close_replacement(exclude)
  local list = read_order(0)
  local index = index_of(list, exclude)
  if index then
    local prev, next_buf = list[index - 1], list[index + 1]
    if prev and is_listed(prev) then
      return prev
    end
    if next_buf and is_listed(next_buf) then
      return next_buf
    end
  else
    for _, bufnr in ipairs(list) do
      if is_listed(bufnr) then
        return bufnr
      end
    end
  end
  return vim.api.nvim_create_buf(true, false)
end

function M.add_buffer_to_tab(tab, bufnr)
  if not vim.api.nvim_tabpage_is_valid(tab) or not is_listed(bufnr) then
    return
  end

  local list = read_order(tab)
  if not index_of(list, bufnr) then
    list[#list + 1] = bufnr
    write_order(tab, list)
    notify_changed()
  end
end

---Remove membership only. The caller notifies after updating all affected tabs/windows.
function M.remove_buffer_from_tab(tab, bufnr)
  local list = read_order(tab)
  local index = index_of(list, bufnr)
  if not index then
    return false
  end
  table.remove(list, index)
  write_order(tab, list)
  return true
end

function M.remove_buffer(bufnr)
  local changed = false
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if M.remove_buffer_from_tab(tab, bufnr) then
      changed = true
    end
  end
  if changed then
    notify_changed()
  end
end

function M.is_shared(bufnr)
  local found = false
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if index_of(read_order(tab), bufnr) then
      if found then
        return true
      end
      found = true
    end
  end
  return false
end

---Move the current buffer in the current tab's list, clamping at either end.
---@param direction number 1: right, -1: left
---@param count integer|nil Number of positions to move; defaults to 1.
function M.move(direction, count)
  local bufnr = vim.api.nvim_get_current_buf()
  local list = read_order(0)
  local index = index_of(list, bufnr)
  if not index then
    return
  end

  local next_index = math.max(1, math.min(#list, index + direction * (count or 1)))
  if next_index == index then
    return
  end
  table.remove(list, index)
  table.insert(list, next_index, bufnr)
  write_order(0, list)
  notify_changed()
end

---Cycle to the next/prev buffer in the current tab's list.
---@param direction number 1: right, -1: left
function M.cycle(direction)
  local list = read_order(0)
  local index = index_of(list, vim.api.nvim_get_current_buf())
  if index then
    local next_index = (index - 1 + direction) % #list + 1
    vim.cmd.buffer(list[next_index])
  end
end

-- Sessions store paths by tab position, never runtime tab handles or buffer numbers.
function M.save_buffer_order()
  local tabs = {}
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local names = {}
    for _, bufnr in ipairs(read_order(tab)) do
      if is_listed(bufnr) then
        local name = utils.buf_to_name(bufnr)
        if name then
          names[#names + 1] = name
        end
      end
    end
    tabs[i] = { bufs = names }
  end
  vim.g.BufferOrder = vim.json.encode({ version = 2, tabs = tabs })
end

local function saved_orders()
  local raw = vim.g.BufferOrder
  if raw then
    local ok, decoded = pcall(vim.json.decode, raw)
    if not ok or type(decoded) ~= "table" then
      return {}
    end
    if decoded.version == 2 and type(decoded.tabs) == "table" then
      return decoded.tabs
    end
    -- Older sessions stored a single list for the current tab.
    return { [vim.fn.tabpagenr()] = { bufs = decoded } }
  end

  local session_file = vim.v.this_session
  if vim.fn.filereadable(session_file) ~= 1 then
    return {}
  end
  local names = {}
  for line in io.lines(session_file) do
    local path = line:match("^badd%s+(.+)$")
    if path then
      path = path:gsub("^%+%d+%s+", ""):gsub("\\ ", " ")
      names[#names + 1] = vim.fn.fnamemodify(path, ":p")
    end
  end
  return { [vim.fn.tabpagenr()] = { bufs = names } }
end

function M.init()
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if #read_order(tab) == 0 then
      write_order(tab, visible_buffers(tab))
    end
  end
end

function M.restore()
  local saved = saved_orders()
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local list = {}
    local entry = saved[i]
    if type(entry) == "table" and type(entry.bufs) == "table" then
      for _, name in ipairs(entry.bufs) do
        local bufnr = vim.fn.bufnr(name)
        if bufnr ~= -1 and is_listed(bufnr) then
          list[#list + 1] = bufnr
        end
      end
    end
    write_order(tab, #list > 0 and list or visible_buffers(tab))
  end
  notify_changed()
end

M.on_tab_enter = notify_changed

function M.on_tab_new_entered()
  write_order(0, visible_buffers(0))
  notify_changed()
end

function M.on_tab_closed()
  -- TabClosedPre is the last chance to read the tab variable. The layout is still locked.
  local closing_bufs = read_order(0)
  vim.schedule(function()
    local in_use = {}
    for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
      for _, bufnr in ipairs(read_order(tab)) do
        in_use[bufnr] = true
      end
    end
    for _, bufnr in ipairs(closing_bufs) do
      if not in_use[bufnr] and is_listed(bufnr) and #vim.fn.win_findbuf(bufnr) == 0 then
        pcall(vim.api.nvim_buf_delete, bufnr, { force = false })
      end
    end
  end)
end

return M
