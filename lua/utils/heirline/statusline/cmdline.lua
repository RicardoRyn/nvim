local colors = require("utils.heirline.colors")

local SearchCount = {
  condition = function()
    return vim.v.hlsearch ~= 0 and vim.o.cmdheight == 0
  end,
  init = function(self)
    local ok, search = pcall(vim.fn.searchcount)
    if ok and search.total then
      self.search = search
    end
  end,
  provider = function(self)
    local search = self.search
    return string.format("[%d/%d]", search.current, math.min(search.total, search.maxcount))
  end,
  hl = function()
    return { fg = colors.cyan, bold = true }
  end,
}

local MacroRec = {
  condition = function()
    return vim.fn.reg_recording() ~= "" and vim.o.cmdheight == 0
  end,
  provider = function()
    return string.format("[:%s]", vim.fn.reg_recording())
  end,
  hl = function()
    return { fg = colors.purple, bold = true }
  end,
  update = {
    "RecordingEnter",
    "RecordingLeave",
  },
}

local SelectionCount = {
  condition = function()
    local mode = vim.fn.mode(1)
    return mode:find("^[vV\22]") ~= nil
  end,
  provider = function()
    local mode = vim.fn.mode(1)
    local lines = math.abs(vim.fn.line(".") - vim.fn.line("v")) + 1
    if mode:find("^V") then
      -- V 或 Vs 为可视行模式
      return string.format("[%dL]", lines)
    elseif mode:find("^\22") then
      -- <C-v> (\22) 为可视块模式
      local cols = math.abs(vim.fn.col(".") - vim.fn.col("v")) + 1
      return string.format("[%dx%d]", lines, cols)
    else
      -- 普通可视模式 v
      local wc = vim.fn.wordcount()
      if wc.visual_chars then
        return string.format("[%dC]", wc.visual_chars)
      end
      -- 兜底计算
      return string.format("[%dC]", math.abs(vim.fn.col(".") - vim.fn.col("v")) + 1)
    end
  end,
  hl = function()
    return { fg = colors.yellow, bold = true }
  end,
  update = { "ModeChanged", "CursorMoved" },
}

local multicursor_ns = vim.api.nvim_get_namespaces()["nvim.multicursor"]

local function multicursor_count()
  return multicursor_ns and #vim.api.nvim_buf_get_extmarks(0, multicursor_ns, 0, -1, {}) or 0
end

local MulticursorCount = {
  provider = function()
    local count = multicursor_count()
    return count > 0 and string.format("[󰇀:%d]", count) or ""
  end,
  hl = function()
    return { fg = colors.cyan, bold = true }
  end,
}

if multicursor_ns then
  local last_count = 0
  -- Q can toggle a cursor without moving or editing, so CursorMoved is not enough.
  vim.api.nvim_create_autocmd("SafeState", {
    group = vim.api.nvim_create_augroup("HeirlineMulticursorCount", { clear = true }),
    desc = "Refresh the statusline when the multicursor count changes",
    callback = function()
      local count = multicursor_count()
      if count ~= last_count then
        last_count = count
        vim.cmd.redrawstatus()
      end
    end,
  })
end

local M = {
  SearchCount = SearchCount,
  MacroRec = MacroRec,
  SelectionCount = SelectionCount,
  MulticursorCount = MulticursorCount,
}

return M
