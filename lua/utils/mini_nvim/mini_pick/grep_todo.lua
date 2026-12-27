-- Project-wide grep for TODO-like keywords, rendered with a colored keyword
-- prefix (like `MiniExtra.pickers.hipatterns`) on top of `MiniPick.builtin.grep`.
--
-- Notes:
-- - `item.text` is intentionally NOT mutated, so the default preview/choose
--   (which parses the `path\0lnum\0col\0text` format) keeps working.
-- - Highlight group per keyword is `MiniHipatterns<Keyword>` (PascalCase).
local M = {}

--- Project-wide grep for TODO-like keywords.
---@param keywords string[] Uppercase keywords, e.g. { "FIX", "TODO" }.
---@param opts table|nil Forwarded to `MiniPick.builtin.grep` as its `opts`.
function M.run(keywords, opts)
  if type(keywords) ~= "table" or #keywords == 0 then
    error("grep_todo: `keywords` must be a non-empty array")
  end

  local kw_set = {}
  for _, kw in ipairs(keywords) do
    kw_set[kw:upper()] = true
  end

  local hl_map = {}
  for kw in pairs(kw_set) do
    hl_map[kw] = "MiniHipatterns" .. kw:sub(1, 1) .. kw:sub(2):lower()
  end

  local find_keyword = function(text)
    local upper = text:upper()
    local first_kw, first_pos = nil, math.huge
    for kw in pairs(kw_set) do
      -- Require `KW:` exactly: leading word-boundary (`%f[%w]`) so partial
      -- matches like `PREFIX:` / `MYTODO:` are excluded, and a literal `:`
      -- right after the keyword so bare `FIX` / `TODO` are excluded.
      local pat = "%f[%w]" .. kw .. ":"
      local s = upper:find(pat)
      if s and s < first_pos then
        first_pos = s
        first_kw = kw
      end
    end
    return first_kw
  end

  -- Parse a single rg output line into {text, path, lnum, col, keyword}.
  -- Tries the null-byte format first (`path\0lnum\0col\0text`), then falls
  -- back to the colon-separated format (`path:lnum:col:text`) which is what
  -- some Windows builds of rg emit when `--field-match-separator \x00`
  -- doesn't take effect.
  local function parse_line(line)
    if type(line) ~= "string" or line == "" then return nil end

    local path, lnum_s, col_s, text
    if line:find("%z") then
      path, lnum_s, col_s, text = line:match("^([^%z]+)%z([^%z]+)%z([^%z]+)%z(.*)$")
    end
    if not path then
      -- Fallback: `path:lnum:col:text`. Avoid matching Windows drive letters
      -- like `C:/...` by anchoring the numeric part explicitly.
      path, lnum_s, col_s, text = line:match("^([^:]+):(%d+):(%d+):(.*)$")
    end
    if not path then return nil end

    return {
      text = line,
      path = path,
      lnum = tonumber(lnum_s),
      col = tonumber(col_s),
      keyword = find_keyword(text or ""),
    }
  end

  -- Normalize whatever item shape the picker hands us into our canonical table.
  local function normalize(item)
    if type(item) == "table" and type(item.text) == "string" then
      if item.path then return item end
      -- Table without `path`: try to (re)parse the raw text line.
      local parsed = parse_line(item.text)
      return parsed or item
    end
    if type(item) == "string" then
      return parse_line(item) or { text = item, path = "", lnum = 0, col = 0 }
    end
    return { text = tostring(item or ""), path = "", lnum = 0, col = 0 }
  end

  local postprocess = function(lines)
    local items = {}
    for i = 1, #(lines or {}) do
      local parsed = parse_line(lines[i])
      if parsed then items[#items + 1] = parsed end
    end
    return items
  end

  local ns_id = vim.api.nvim_create_namespace("mini-pick-grep-todo")
  local show = function(buf_id, items, query)
    if type(items) ~= "table" then items = {} end

    -- Normalize every incoming item into our canonical table shape.
    local norm = {}
    for i = 1, #items do
      norm[i] = normalize(items[i])
    end

    -- Compute prefix width (number of display cells) for keyword alignment.
    local prefix_width = 0
    for i = 1, #norm do
      local item = norm[i]
      if type(item.keyword) == "string" and item.keyword ~= "" then
        local ok, w = pcall(vim.fn.strchars, item.keyword)
        if ok and w and w > prefix_width then prefix_width = w end
      end
    end

    -- Build lines: "KEYWORD<pad> | <text>" where <text> is the raw rg line
    -- with any null bytes replaced by a visible pipe. Always emit one line
    -- per item so the picker's line index stays in sync with `items`.
    local tab = string.rep(" ", vim.o.tabstop > 0 and vim.o.tabstop or 4)
    local lines = {}
    for i = 1, #norm do
      local item = norm[i]
      local raw = type(item.text) == "string" and item.text or ""
      if raw == "" then
        lines[i] = ""
      else
        local text = raw:gsub("%z", "│"):gsub("[\r\n]+", " "):gsub("\t", tab)
        local kw = type(item.keyword) == "string" and item.keyword or ""
        local ok, kw_w = pcall(vim.fn.strchars, kw)
        if not ok or not kw_w then kw_w = #kw end
        local pad = prefix_width > kw_w and string.rep(" ", prefix_width - kw_w) or ""
        if prefix_width > 0 then
          lines[i] = (kw .. pad) .. " │ " .. text
        else
          lines[i] = text
        end
      end
    end

    vim.api.nvim_buf_set_lines(buf_id, 0, -1, false, lines)

    -- Apply keyword highlight only where we actually have a keyword.
    vim.api.nvim_buf_clear_namespace(buf_id, ns_id, 0, -1)
    for i = 1, #norm do
      local item = norm[i]
      local kw = type(item.keyword) == "string" and item.keyword or nil
      if kw and kw ~= "" and hl_map[kw] then
        pcall(vim.api.nvim_buf_set_extmark, buf_id, ns_id, i - 1, 0, {
          end_row = i - 1,
          end_col = #kw + 1,
          hl_group = hl_map[kw],
          priority = 200,
        })
      end
    end
  end

  local pattern = "\\b(" .. table.concat(keywords, "|") .. "):"
  local final_opts = vim.tbl_deep_extend("force", { source = { show = show } }, opts or {})
  MiniPick.builtin.grep({ pattern = pattern, postprocess = postprocess }, final_opts)
end

return M
