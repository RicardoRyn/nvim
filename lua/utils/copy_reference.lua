local M = {}

--- Copy a reference to the clipboard.
--- Normal mode:         @path/to/file.lua             (whole file)
--- Linewise (V):        @path/to/file.lua :L142-L149  (single line: :L142)
--- Charwise/Blockwise:  @path/to/file.lua :L146:C7-L148:C9
--- Path is relative to the current working directory; columns are 1-based.
function M.copy()
  local mode = vim.fn.mode()

  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  if path == "" then
    path = "[No Name]"
  end

  -- Not in Visual mode: reference the whole file
  if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
    local ref = "@" .. path
    vim.fn.setreg("+", ref)
    vim.fn.setreg('"', ref)
    vim.notify(ref, vim.log.levels.INFO, { title = "Copied reference" })
    return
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

  local ref = ("@%s :%s"):format(path, loc)
  vim.fn.setreg("+", ref)
  vim.fn.setreg('"', ref)
  vim.notify(ref, vim.log.levels.INFO, { title = "Copied reference" })

  local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
  vim.api.nvim_feedkeys(esc, "n", false)
end

return M
