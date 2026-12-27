local utils = require("heirline.utils")
local colors = require("utils.heirline.colors")

local Tabpage = {
  provider = function(self)
    local name = vim.t[self.tabpage].tab_name
    local label = name and (self.tabnr .. ": " .. name) or tostring(self.tabnr)
    return "%" .. self.tabnr .. "T " .. label .. " %T"
  end,
  hl = function(self)
    if self.is_active then
      return { fg = colors.background, bg = colors.blue }
    end
    return { fg = utils.get_highlight("TabLine").fg }
  end,
}

local TabpageClose = {
  condition = function()
    return #vim.api.nvim_list_tabpages() >= 2
  end,
  provider = "%999X  %X",
  hl = function()
    return { fg = utils.get_highlight("TabLine").fg }
  end,
}

return {
  utils.make_tablist(Tabpage),
  TabpageClose,
}
