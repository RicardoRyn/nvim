local pick = require("utils.buffer_actions.state")
local utils = require("heirline.utils")
local colors = require("utils.heirline.colors")
local FileIcon = require("utils.heirline.statusline.file_others").get_fileicon()

local TablineBufnr = {
  provider = function(self)
    return " " .. (pick.pick_labels[self.bufnr] or self.bufnr) .. ". "
  end,
  hl = function()
    if pick.is_picking then
      return { fg = colors.red, bold = true }
    end
    return { fg = utils.get_highlight("Comment").fg }
  end,
}

local TablinePinMark = {
  provider = function(self)
    return vim.b[self.bufnr].buffer_actions_pinned and "󰐃 " or ""
  end,
  hl = { fg = colors.red },
}

local TablineFileName = {
  provider = function(self)
    return self.filename == "" and "[No Name]" or vim.fn.fnamemodify(self.filename, ":t")
  end,
  hl = function(self)
    return { bold = self.is_active or self.is_visible, italic = true, underline = self.is_active }
  end,
}

local TablineFileFlags = {
  {
    condition = function(self)
      return vim.bo[self.bufnr].modified
    end,
    provider = "  ",
    hl = { fg = "green" },
  },
  {
    condition = function(self)
      local bo = vim.bo[self.bufnr]
      return not bo.modifiable or bo.readonly
    end,
    provider = function(self)
      return vim.bo[self.bufnr].buftype == "terminal" and "  " or "  "
    end,
    hl = { fg = "orange" },
  },
}

local function buffer_highlight(self)
  return self.is_active and "TabLineSel" or "TabLine"
end

local function close_buffer(_, bufnr)
  vim.schedule(function()
    require("utils.buffer_actions").close(bufnr)
  end)
end

local TablineFileNameBlock = {
  init = function(self)
    self.filename = vim.api.nvim_buf_get_name(self.bufnr)
  end,
  hl = buffer_highlight,
  on_click = {
    callback = function(self, bufnr, _, button)
      if button == "m" then
        close_buffer(self, bufnr)
      else
        vim.api.nvim_win_set_buf(0, bufnr)
      end
    end,
    minwid = function(self)
      return self.bufnr
    end,
    name = "heirline_tabline_buffer_callback",
  },
  TablineBufnr,
  TablinePinMark,
  FileIcon,
  TablineFileName,
  TablineFileFlags,
}

local TablineCloseButton = {
  condition = function(self)
    return not vim.bo[self.bufnr].modified
  end,
  { provider = " " },
  {
    provider = " ",
    hl = { fg = "gray" },
    on_click = {
      callback = close_buffer,
      minwid = function(self)
        return self.bufnr
      end,
      name = "heirline_tabline_close_buffer_callback",
    },
  },
}

local TablineBufferBlock = utils.surround({ "", "" }, function(self)
  return utils.get_highlight(buffer_highlight(self)).bg
end, { TablineFileNameBlock, TablineCloseButton })

return utils.make_buflist(
  TablineBufferBlock,
  { provider = "", hl = { fg = "gray" } },
  { provider = "", hl = { fg = "gray" } },
  function()
    return vim.t.buffer_actions_order or {}
  end,
  false
)
