-- Side preview window for `mini.pick` pickers.
local M = {}

local config = { orientation = "vertical", ratio = 0.6, poll_ms = 50 }
local state = {
  win_id = nil,
  buf_id = nil,
  last_item = nil,
  last_signature = nil,
  is_hidden = false,
  preview_func = nil,
  has_preview_func = false,
}
local cache = { win_config = {} }
local scroll_map = { up = "<C-b>", down = "<C-f>", left = "zH", right = "zL" }
local timer = vim.uv.new_timer()

local function stop_poll()
  if timer:is_active() then
    timer:stop()
  end
end

local function reset()
  stop_poll()
  state.win_id = nil
  state.buf_id = nil
  state.last_item = nil
  state.last_signature = nil
  state.is_hidden = false
  state.preview_func = nil
  state.has_preview_func = false
  cache.win_config = {}
end

local function has_win() return state.win_id ~= nil and vim.api.nvim_win_is_valid(state.win_id) end

local function main_win()
  local picker_state = MiniPick.get_picker_state()
  local win_id = picker_state and picker_state.windows and picker_state.windows.main
  if win_id == nil or not vim.api.nvim_win_is_valid(win_id) then
    return nil
  end
  return win_id
end

local function create_buf()
  state.buf_id = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(state.buf_id, "minipick://" .. state.buf_id .. "/preview")
  vim.bo[state.buf_id].bufhidden = "wipe"
  vim.bo[state.buf_id].matchpairs = ""
  vim.b[state.buf_id].minicursorword_disable = true
  vim.b[state.buf_id].miniindentscope_disable = true
end

local function create_win(win_config)
  win_config.style = "minimal"
  state.win_id = vim.api.nvim_open_win(state.buf_id, false, win_config)
  vim.wo[state.win_id].foldenable = false
  vim.wo[state.win_id].foldmethod = "manual"
  vim.wo[state.win_id].linebreak = true
  vim.wo[state.win_id].scrolloff = 0
  vim.wo[state.win_id].winhighlight = "NormalFloat:MiniPickNormal,FloatBorder:MiniPickBorder"
  vim.wo[state.win_id].wrap = true
end

local function close_buf()
  pcall(vim.api.nvim_buf_delete, state.buf_id, { force = true })
  state.buf_id = nil
end

local function close_win()
  if has_win() then
    pcall(vim.api.nvim_win_close, state.win_id, true)
  end
  state.win_id = nil
end

local function close()
  close_win()
  close_buf()
  state.last_item = nil
  state.last_signature = nil
end

-- `MiniPick.get_picker_opts()` deep copies the whole `opts` table (including
-- `source.items`), so resolve the preview function only once per picker.
local function get_preview_func()
  if not state.has_preview_func then
    local opts = MiniPick.get_picker_opts()
    state.preview_func = opts and opts.source and opts.source.preview or nil
    state.has_preview_func = true
  end
  return state.preview_func
end

---@param item table | nil
local function show_preview(item)
  local preview_func = get_preview_func()
  if item ~= nil and preview_func ~= nil then
    pcall(preview_func, state.buf_id, item)
  else
    vim.api.nvim_buf_set_lines(state.buf_id, 0, -1, false, {})
  end
end

local function render_item(item)
  create_buf()
  if not has_win() then
    return
  end
  vim.api.nvim_win_set_buf(state.win_id, state.buf_id)
  show_preview(item)
end

local function compute_border_size(border)
  local n = type(border) == "table" and #border or 0
  if n == 0 then
    return 2
  elseif config.orientation == "vertical" then
    return ((border[3 % n + 1] == "" and 0 or 1) + (border[7 % n + 1] == "" and 0 or 1))
  else
    return ((border[1 % n + 1] == "" and 0 or 1) + (border[5 % n + 1] == "" and 0 or 1))
  end
end

local function compute_layout(window_config, preview_config)
  local preview_ratio = config.ratio
  local border_size = compute_border_size(window_config.border)
  if window_config.width > 75 then -- horizontal preview when window is 75 columns or less
    local preview_width = math.floor(preview_ratio * window_config.width)
    local picker_width = window_config.width - preview_width - border_size
    window_config.width = picker_width
    preview_config.width = preview_width
    preview_config.col = window_config.col + picker_width + border_size
  else
    local preview_height = math.floor(preview_ratio * window_config.height)
    local picker_height = window_config.height - preview_height
    preview_config.height = preview_height
    window_config.height = picker_height
    preview_config.row = window_config.row - picker_height - border_size
  end
end

function M.setup(opts) config = vim.tbl_deep_extend("force", config, opts or {}) end

function M.scroll(direction)
  if not has_win() then
    return
  end
  local keys = vim.api.nvim_replace_termcodes(scroll_map[direction], true, true, true)
  vim.api.nvim_win_call(state.win_id, function() vim.cmd("normal! " .. keys) end)
end

local function cache_win_config()
  local win_id = main_win()
  if win_id == nil then
    return
  end
  local window_config = vim.api.nvim_win_get_config(win_id)
  local keys = { "anchor", "border", "col", "height", "relative", "row", "width", "zindex" }
  for _, key in ipairs(keys) do
    cache.win_config[key] = window_config[key]
  end
end

local function layout()
  local win_id = main_win()
  if win_id == nil then
    return
  end

  local window_config = vim.deepcopy(cache.win_config)
  local preview_config = vim.deepcopy(cache.win_config)
  compute_layout(window_config, preview_config)

  vim.api.nvim_win_set_config(win_id, window_config)

  if not has_win() then
    create_buf()
    create_win(preview_config)
  else
    vim.api.nvim_win_set_config(state.win_id, preview_config)
  end
end

-- Moving focus inside a picker fires no event (`MiniPickMatch` only covers
-- query/match updates), so detect the current item from what mini.pick
-- renders: it keeps the window cursor on the current item's line and
-- re-renders the buffer on every move. The row alone is not enough, because
-- it stops changing once the visible range starts scrolling.
local function current_signature(win_id)
  local buf_id = vim.api.nvim_win_get_buf(win_id)
  local row = vim.api.nvim_win_get_cursor(win_id)[1]
  local line = vim.api.nvim_buf_get_lines(buf_id, row - 1, row, false)[1] or ""
  return row .. "|" .. line
end

local function refresh_item()
  if state.is_hidden then
    return
  end
  local win_id = main_win()
  if win_id == nil or not has_win() then
    return
  end

  local signature = current_signature(win_id)
  if signature == state.last_signature then
    return
  end
  state.last_signature = signature

  local matches = MiniPick.get_picker_matches()
  local current_item = matches and matches.current or nil
  if current_item == state.last_item then
    return
  end
  state.last_item = current_item

  render_item(current_item)
end

function M.update()
  vim.schedule(vim.cmd.redraw)
  if state.is_hidden then
    close()
    return
  end
  layout()
  refresh_item()
end

-- Timers and scheduled callbacks do run while mini.pick blocks in
-- `getcharstr()`, which is what makes polling viable here.
local function start_poll()
  stop_poll()
  local tick = vim.schedule_wrap(function()
    if not MiniPick.is_picker_active() then
      stop_poll()
      return
    end
    refresh_item()
  end)
  timer:start(config.poll_ms, config.poll_ms, tick)
end

function M.start()
  cache_win_config()
  M.update()
  start_poll()
end

function M.toggle()
  MiniPick.refresh()
  state.is_hidden = not state.is_hidden
  M.update()
end

function M.stop()
  close()
  reset()
end

-- Update preview on picker refresh
local mini_pick = require("mini.pick")
local mini_pick_refresh = mini_pick.refresh
mini_pick.refresh = function()
  mini_pick_refresh()
  if mini_pick.is_picker_active() then
    cache_win_config()
    vim.schedule(M.update)
  end
end

return M
