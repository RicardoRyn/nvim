-- Picker over all `MiniIcons` entries; choosing one inserts its glyph at the
-- cursor position of the window that was current when the picker was opened.
local M = {}

local icon_cache
local icon_ns_id

local function build_cache()
  icon_cache = {}
  for _, cat in ipairs({ "directory", "extension", "file", "filetype", "lsp", "os" }) do
    for _, name in ipairs(MiniIcons.list(cat)) do
      local glyph, hl = MiniIcons.get(cat, name)
      table.insert(icon_cache, {
        glyph = glyph,
        text = glyph .. "  " .. name .. "  [" .. cat .. "]",
        hl = hl,
        category = cat,
      })
    end
  end
end

local function show(buf_id, items, query)
  local lines = {}
  for i, item in ipairs(items) do
    lines[i] = item.text
  end
  vim.api.nvim_buf_set_lines(buf_id, 0, -1, false, lines)
  vim.api.nvim_buf_clear_namespace(buf_id, icon_ns_id, 0, -1)
  for i, item in ipairs(items) do
    vim.api.nvim_buf_set_extmark(buf_id, icon_ns_id, i - 1, 0, {
      end_col = #item.glyph,
      hl_group = item.hl,
      priority = 200,
    })
  end
  return icon_ns_id
end

function M.pick()
  if not icon_cache then
    build_cache()
  end
  if not icon_ns_id then
    icon_ns_id = vim.api.nvim_create_namespace("mini-pick-icons")
  end

  local buf = vim.api.nvim_get_current_buf()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))

  local choose = function(item)
    MiniPick.stop()
    local line = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] or ""
    local new_line = line:sub(1, col) .. item.glyph .. line:sub(col + 1)
    vim.api.nvim_buf_set_lines(buf, row - 1, row, false, { new_line })
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_buf(win) == buf then
        vim.api.nvim_win_set_cursor(win, { row, col + #item.glyph })
        break
      end
    end
  end

  MiniPick.start({
    source = {
      items = icon_cache,
      name = "Icons",
      show = show,
      choose = choose,
    },
  })
end

return M
