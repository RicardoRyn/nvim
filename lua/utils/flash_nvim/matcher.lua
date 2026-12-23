-- Pinyin matcher for flash.nvim: typing "nihao" or "nh" matches 你好.
-- Only the visible range flash hands us is scanned. Labels are assigned here too:
-- flash's own labeler reserves keys with a vim regex, which knows nothing about pinyin.

local pinyin = require("utils.flash_nvim.pinyin")

local M = {}

-- Split a line into code points, keeping the 0-based byte column flash expects.
local function glyphs(line)
  local ret, i = {}, 1
  while i <= #line do
    local byte = line:byte(i)
    local size = byte < 0x80 and 1 or byte < 0xE0 and 2 or byte < 0xF0 and 3 or 4
    ret[#ret + 1] = { text = line:sub(i, i + size - 1), col = i - 1 }
    i = i + size
  end
  return ret
end

-- Every glyph is matched by its pinyin codes and by its own text, so plain
-- ASCII and directly typed Chinese keep working.
local function codes_of(dict, char, lowercase)
  local literal = lowercase and char:lower() or char
  local codes = dict[char]
  if not codes then
    return { literal }
  end
  local ret = { literal }
  vim.list_extend(ret, codes)
  return ret
end

-- Keys that would extend the match with the next glyph. Only ASCII can be a label.
local function head_keys(glyph)
  local keys = {}
  if glyph then
    for _, code in ipairs(glyph.codes) do
      if code:byte(1) < 0x80 then
        keys[code:sub(1, 1)] = true
      end
    end
  end
  return keys
end

-- Keys that would carry on a syllable already started by `prefix`.
local function next_letters(glyph, prefix)
  local keys = {}
  local size = #prefix
  for _, code in ipairs(glyph.codes) do
    if #code > size and code:sub(1, size) == prefix then
      keys[code:sub(size + 1, size + 1)] = true
    end
  end
  return keys
end

-- Depth-first walk over the codes of consecutive glyphs. Returns the index of the
-- last consumed glyph and the keys that must not become labels.
local function walk(gs, index, used, query)
  local glyph = gs[index]
  if not glyph then
    return
  end
  local rest = query:sub(used + 1)
  for _, code in ipairs(glyph.codes) do
    local size = #code
    if rest:sub(1, size) == code then
      -- Whole syllable consumed.
      if #rest == size then
        return index, head_keys(gs[index + 1])
      end
      local stop, keys = walk(gs, index + 1, used + size, query)
      if stop then
        return stop, keys
      end
    elseif size > 1 and code:byte(1) < 0x80 then
      if code:sub(1, #rest) == rest then
        -- Query ends inside the syllable: still a match, reserve the next letter.
        return index, next_letters(glyph, rest)
      elseif code:sub(1, 1) == rest:sub(1, 1) then
        -- Initial: a single letter stands for the whole syllable.
        local stop, keys = walk(gs, index + 1, used + 1, query)
        if stop then
          return stop, keys
        end
      end
    end
  end
end

---@type fun(win: integer, state: Flash.State, range: {from: Pos, to: Pos}): Flash.Match[]
function M.matcher(win, state, range)
  local query = state.pattern()
  if query == "" then
    return {}
  end
  local lowercase = vim.o.ignorecase and not (vim.o.smartcase and query:find("%u"))
  if lowercase then
    query = query:lower()
  end

  local dict = pinyin.get()
  local buf = vim.api.nvim_win_get_buf(win)
  local first = math.max(1, range.from[1])
  local last = math.min(range.to[1], vim.api.nvim_buf_line_count(buf))
  if first > last then
    return {}
  end

  local ret = {}
  for offset, line in ipairs(vim.api.nvim_buf_get_lines(buf, first - 1, last, false)) do
    local row = first + offset - 1
    local gs = glyphs(line)
    for _, glyph in ipairs(gs) do
      glyph.codes = codes_of(dict, glyph.text, lowercase)
    end
    -- Keep the earliest ending match, drop anything overlapping it.
    local covered = -1
    for start = 1, #gs do
      if gs[start].col > covered then
        local stop, keys = walk(gs, start, 0, query)
        if stop then
          covered = gs[stop].col
          ret[#ret + 1] = {
            win = win,
            pos = { row, gs[start].col },
            end_pos = { row, gs[stop].col },
            next = keys,
          }
        end
      end
    end
  end
  return ret
end

---@type fun(matches: Flash.Match[], state: Flash.State)
function M.labeler(matches, state)
  -- A label wins over further input, so any key that could extend a match is unusable.
  local blocked = {}
  for _, match in ipairs(matches) do
    for key in pairs(match.next or {}) do
      blocked[key] = true
    end
    if match.label ~= false then
      match.label = nil
    end
  end

  local pool = {}
  for _, label in ipairs(state:labels()) do
    if not blocked[label] then
      pool[#pool + 1] = label
    end
  end

  -- Label visible matches only, and just the first one of a closed fold.
  local ordered, folds = {}, {}
  for _, match in ipairs(matches) do
    local line = match.pos[1]
    local fold = vim.fn.foldclosed(line)
    if match.label ~= false then
      if fold == -1 then
        ordered[#ordered + 1] = match
      elseif fold == line and not folds[fold] then
        folds[fold] = true
        ordered[#ordered + 1] = match
      end
    end
  end

  local cursor = vim.api.nvim_win_get_cursor(state.win)
  local columns = vim.go.columns
  local origin = cursor[1] * columns + cursor[2]
  local function distance(match)
    return math.abs(match.pos[1] * columns + match.pos[2] - origin)
  end
  table.sort(ordered, function(a, b)
    if a.win ~= b.win then
      return a.win == state.win
    end
    if a.win == state.win and state.opts.label.distance then
      return distance(a) < distance(b)
    end
    if a.pos[1] ~= b.pos[1] then
      return a.pos[1] < b.pos[1]
    end
    return a.pos[2] < b.pos[2]
  end)

  for i, match in ipairs(ordered) do
    match.label = pool[i]
  end
end

return M