local M = {}

--- Copy a reference to the clipboard.
--- Normal mode:         @path/to/file.lua             (whole file)
--- Linewise (V):        @path/to/file.lua :L142-L149  (single line: :L142)
--- Charwise/Blockwise:  @path/to/file.lua :L146:C7-L148:C9
--- Paths are relative to the current working directory; columns are 1-based.

local function is_visual(mode)
  return mode == "v" or mode == "V" or mode == "\22"
end

local function buffer_path(bufnr)
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":.")
  if path == "" then
    path = "[No Name]"
  end
  return "@" .. path
end

local function current_reference()
  local mode = vim.fn.mode()
  local ref = buffer_path(0)

  -- Not in Visual mode: reference the whole file
  if not is_visual(mode) then
    return ref, false
  end

  local p1, p2 = vim.fn.getpos("v"), vim.fn.getpos(".")
  local l1, c1, l2, c2 = p1[2], p1[3], p2[2], p2[3]

  -- Normalize so (l1, c1) is always the start of the selection
  if l1 > l2 or (l1 == l2 and c1 > c2) then
    l1, c1, l2, c2 = l2, c2, l1, c1
  end

  local loc
  if mode == "V" then
    loc = l1 == l2 and ("L%d"):format(l1) or ("L%d-L%d"):format(l1, l2)
  else
    if mode == "\22" then -- blockwise: columns are independent of cursor direction
      c1, c2 = math.min(c1, c2), math.max(c1, c2)
    end
    loc = ("L%d:C%d-L%d:C%d"):format(l1, c1, l2, c2)
  end

  return ("%s :%s"):format(ref, loc), true
end

local function copy(ref)
  vim.fn.setreg("+", ref)
  vim.fn.setreg('"', ref)
  vim.notify(ref, vim.log.levels.INFO, { title = "Copied reference" })
end

local function leave_visual(visual)
  if visual then
    local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
    vim.api.nvim_feedkeys(esc, "n", false)
  end
end

--- Copy only the current file/selection reference.
function M.copy_file()
  local ref, visual = current_reference()
  copy(ref)
  leave_visual(visual)
end

--- Copy all listed buffer paths, one per line. Only the current buffer includes
--- a line/column range when invoked from Visual mode.
function M.copy_buffers()
  local current = vim.api.nvim_get_current_buf()
  local current_ref, visual = current_reference()
  local refs = {}

  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.fn.buflisted(bufnr) == 1 then
      refs[#refs + 1] = bufnr == current and current_ref or buffer_path(bufnr)
    end
  end

  copy(table.concat(refs, "\n"))
  leave_visual(visual)
end

return M
