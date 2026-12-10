local M = {}

-- Avoid jj process contention when Hunk.nvim or merge-tools.vimdiff triggers diff-related modes.
if require("utils.special_mode").is_active() then
  M.is_jj_repo = function()
    return false
  end
  M.get_status_text = function()
    return ""
  end
  M.get_status_style = function()
    return nil
  end
  return M
end

local jj_args = {
  "jj",
  "log",
  "--revisions",
  "@",
  "--no-graph",
  "--limit",
  "1",
  "--template",
  [[
separate(" ",
  change_id.shortest(4),
  bookmarks,
  concat(
    if(conflict, "💥"),
    if(divergent, "🚧"),
    if(hidden, "👻"),
    if(immutable, "🔒"),
  ),
  if(
    empty,
    "○",
    "●"
  ),
  coalesce(
    truncate_end(29, description.first_line(), "…"),
    ""
  )
)
]],
}

local status_symbols = {
  conflicted = "💥",
  divergent = "🚧",
  immutable = "🔒",
  empty = "○",
}

local async = vim.async
local cached_status = ""
local is_exiting = false
local refresh_task = nil
local last_jj_root = nil

local root_cache = {}

local function get_jj_root()
  local path = vim.api.nvim_buf_get_name(0)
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
  if not is_exiting then
    vim.api.nvim_exec_autocmds("User", { pattern = "JJStatusUpdated" })
  end
end

local function cancel_refresh()
  local task = refresh_task
  -- Invalidate the task before closing it so its completion cannot publish.
  refresh_task = nil
  if task then
    task:close()
  end
end

local function request_refresh(force_refresh, skip_debounce)
  if is_exiting then
    return
  end

  local jj_root = get_jj_root()
  local root_changed = jj_root ~= last_jj_root
  if not root_changed and not force_refresh then
    return
  end

  cancel_refresh()
  last_jj_root = jj_root
  if root_changed and cached_status ~= "" then
    cached_status = ""
    vim.schedule(notify_status_updated)
  end
  if not jj_root then
    return
  end

  local task = async.run(function()
    if not skip_debounce then
      async.sleep(100)
    end
    local ok, result = async.pawait(3, vim.system, jj_args, { cwd = jj_root, text = true })
    return ok and result or nil
  end)
  refresh_task = task
  task:on_complete(vim.schedule_wrap(function(err, result)
    if is_exiting or refresh_task ~= task then
      return
    end
    refresh_task = nil
    if get_jj_root() ~= jj_root then
      return
    end

    if not err and result and result.code == 0 then
      cached_status = " " .. vim.trim(result.stdout)
    else
      cached_status = ""
    end
    notify_status_updated()
  end))
end

local function fg_from_hl(name, fallback)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  if ok and hl and hl.fg then
    return string.format("#%06x", hl.fg)
  end
  return fallback
end

local augroup = vim.api.nvim_create_augroup("SetupJJLog", { clear = true })

vim.api.nvim_create_autocmd("BufWritePost", {
  group = augroup,
  callback = function()
    request_refresh(true)
  end,
})

vim.api.nvim_create_autocmd("BufEnter", {
  group = augroup,
  callback = function()
    request_refresh(false)
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = augroup,
  callback = function()
    is_exiting = true
    cancel_refresh()
  end,
})

vim.schedule(function()
  request_refresh(false, true)
end)

--- Check whether the current buffer belongs to a JJ workspace, using cwd for unnamed buffers.
--- Always returns false in diff/merge mode, even inside a JJ workspace.
---@return boolean
M.is_jj_repo = function()
  return get_jj_root() ~= nil
end

--- Return the cached statusline text without running `jj` or waiting for it.
--- Returns an empty string when no status is available. Listen for the `User JJStatusUpdated` event to redraw.
---@return string
M.get_status_text = function()
  return cached_status
end

--- Return the display style for the cached status, or nil if there is no status text.
--- `fg` is a `#rrggbb` color and `gui` is `bold`.
---@return { fg: string, gui: string }|nil
M.get_status_style = function()
  if cached_status == "" then
    return nil
  end

  if
    cached_status:find(status_symbols.conflicted)
    or cached_status:find(status_symbols.divergent)
    or cached_status:find(status_symbols.immutable)
  then
    return { fg = fg_from_hl("DiagnosticError", "#ff0000"), gui = "bold" }
  elseif cached_status:find(status_symbols.empty) then
    return { fg = fg_from_hl("DiffAdded", "#00ff00"), gui = "bold" }
  else
    return { fg = fg_from_hl("DiagnosticWarn", "#ffff00"), gui = "bold" }
  end
end

return M
