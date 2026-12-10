local M = {}

local max_bytes = 5 * 1024 * 1024
local max_cached_images = 3
local cache, cache_order = {}, {}
local terminal_supported
local active
local is_exiting = false

local function supports_images()
  if terminal_supported ~= nil then
    return terminal_supported
  end
  local img = vim.ui.img
  if not (img and img.set and img.del and img._supported) then
    terminal_supported = false
    return false
  end
  if not vim.iter(vim.api.nvim_list_uis()):any(function(ui)
    return ui.stdout_tty
  end) then
    return false
  end

  -- The experimental probe waits for a response, so never run it inside a MiniFiles event.
  terminal_supported = false
  local ok, supported = pcall(img._supported, { timeout = 500 })
  terminal_supported = ok and supported == true
  return terminal_supported
end

local function get_preview(mini_files)
  if not mini_files.config.windows.preview then
    return
  end
  local state = mini_files.get_explorer_state()
  if not state then
    return
  end
  local preview = state.windows[#state.windows]
  local current_win = vim.api.nvim_get_current_win()
  if not preview or preview.win_id == current_win or not vim.api.nvim_win_is_valid(preview.win_id) then
    return
  end
  local focused = state.branch[state.depth_focus]
  local has_focus = vim.iter(state.windows):any(function(window)
    return window.win_id == current_win and window.path == focused
  end)
  if not has_focus then
    return
  end
  local entry = mini_files.get_fs_entry()
  if entry and entry.fs_type == "file" and preview.path == entry.path and entry.path:lower():sub(-4) == ".png" then
    return preview
  end
end

local function read_u32(bytes, offset)
  local a, b, c, d = bytes:byte(offset, offset + 3)
  return ((a * 256 + b) * 256 + c) * 256 + d
end

local function load_png(path)
  local stat = vim.uv.fs_stat(path)
  if not stat or stat.type ~= "file" or stat.size < 33 or stat.size > max_bytes then
    return
  end

  local cached = cache[path]
  if cached and cached.size == stat.size and vim.deep_equal(cached.mtime, stat.mtime) then
    return cached
  end
  local ok, bytes = pcall(vim.fn.readblob, path, 0, max_bytes + 1)
  if not ok or #bytes < 33 or #bytes > max_bytes or bytes:sub(1, 16) ~= "\137PNG\r\n\26\n\0\0\0\13IHDR" then
    return
  end
  local width, height = read_u32(bytes, 17), read_u32(bytes, 21)
  if width == 0 or height == 0 or width >= 2 ^ 31 or height >= 2 ^ 31 then
    return
  end

  if not cached then
    if #cache_order == max_cached_images then
      cache[table.remove(cache_order, 1)] = nil
    end
    cache_order[#cache_order + 1] = path
  end
  local png = { bytes = bytes, width = width, height = height, size = stat.size, mtime = stat.mtime }
  cache[path] = png
  return png
end

local function placement(win_id, png)
  local config = vim.api.nvim_win_get_config(win_id)
  if config.relative ~= "editor" then
    return
  end
  -- screenpos() returns one-based screen coordinates inside the border, including any tabline offset.
  local pos = vim.fn.screenpos(win_id, 1, 1)
  local width = math.min(config.width, vim.o.columns - pos.col + 1)
  local border = config.border
  local bottom = type(border) == "table" and border[6] or nil
  local has_bottom_border = bottom ~= nil and bottom ~= ""
  local height = vim.o.lines - vim.o.cmdheight - (vim.o.laststatus > 0 and 1 or 0) - pos.row + 1
  height = height - (has_bottom_border and 1 or 0)
  if pos.row < 1 or pos.col < 1 or width < 1 or height < 1 then
    return
  end

  local scale = math.min(width / png.width, height / (png.height / 2))
  local opts = {
    row = pos.row,
    col = pos.col,
    width = math.max(1, math.min(width, math.floor(png.width * scale + 0.5))),
    height = math.max(1, math.min(height, math.floor(png.height * scale / 2 + 0.5))),
    zindex = 1,
  }
  return opts
end

local function prepare_window(win_id, png, opts)
  local buf = vim.api.nvim_win_get_buf(win_id)
  local label = ("PNG · %d × %d"):format(png.width, png.height)
  -- MiniFiles derives float height from the buffer's line count. Pad the caption buffer
  -- to the image's display size so the frame hugs the image instead of the whole screen.
  if vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] ~= label or vim.api.nvim_buf_line_count(buf) ~= opts.height then
    local lines = { label }
    for i = 2, opts.height do
      lines[i] = ""
    end
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modified = false
  end
  if vim.api.nvim_win_get_height(win_id) ~= opts.height then
    vim.api.nvim_win_set_height(win_id, opts.height)
  end
  if vim.api.nvim_win_get_width(win_id) ~= opts.width then
    vim.api.nvim_win_set_width(win_id, opts.width)
  end
end

local function clear_image()
  if active then
    local id = active.id
    active = nil
    pcall(vim.ui.img.del, id)
  end
end

local function refresh(mini_files)
  local preview = get_preview(mini_files)
  if not preview or not supports_images() then
    clear_image()
    return
  end

  -- The first terminal probe can run the event loop; the selection may have changed.
  preview = not is_exiting and get_preview(mini_files)
  local png = preview and load_png(preview.path)
  if not png then
    clear_image()
    return
  end
  local opts = placement(preview.win_id, png)
  if not opts then
    clear_image()
    return
  end
  prepare_window(preview.win_id, png, opts)

  if active and active.path == preview.path and active.png == png then
    active.win_id = preview.win_id
    if not vim.deep_equal(active.opts, opts) then
      vim.cmd.redraw()
      if pcall(vim.ui.img.set, active.id, opts) then
        active.opts = opts
      else
        clear_image()
      end
    end
    return
  end

  clear_image()
  vim.cmd.redraw()
  local ok, id = pcall(vim.ui.img.set, png.bytes, opts)
  if ok then
    active = { id = id, path = preview.path, win_id = preview.win_id, png = png, opts = opts }
  end
end

--- Register PNG preview handlers alongside the existing MiniFiles extensions.
function M.setup(mini_files, group)
  local pending
  local function schedule_refresh()
    if pending or is_exiting then
      return
    end
    local request = {}
    pending = request
    -- Buffer and window events can fire before the layout is ready. Resolve the preview
    -- only after MiniFiles returns, and coalesce all events from the same layout pass.
    vim.schedule(function()
      if pending == request then
        pending = nil
        refresh(mini_files)
      end
    end)
  end

  local function stop_preview()
    pending = nil
    clear_image()
  end

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = { "MiniFilesBufferUpdate", "MiniFilesWindowUpdate" },
    callback = schedule_refresh,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "MiniFilesExplorerClose",
    callback = function()
      stop_preview()
      cache, cache_order = {}, {}
    end,
  })
  vim.api.nvim_create_autocmd({ "WinEnter", "VimResized" }, {
    group = group,
    callback = schedule_refresh,
  })
  vim.api.nvim_create_autocmd("TabLeave", {
    group = group,
    callback = stop_preview,
  })
  vim.api.nvim_create_autocmd("WinClosed", {
    group = group,
    callback = function(args)
      if active and active.win_id == tonumber(args.match) then
        clear_image()
      end
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      is_exiting = true
      stop_preview()
    end,
  })
end

return M
