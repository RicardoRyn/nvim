local colors = require("utils.heirline.colors")

local Sidekick = {
  condition = function()
    local ok, status = pcall(function()
      return require("sidekick.status").cli()
    end)
    return ok and #status > 0
  end,
  provider = function()
    local status = require("sidekick.status").cli()
    return " " .. (#status > 1 and #status or "") .. " "
  end,
  hl = function()
    return { fg = colors.cyan }
  end,
}

local Cxrefine = {
  condition = function()
    local ok, status = pcall(function()
      return require("cxrefine").statusline()
    end)
    return ok and type(status) == "string" and status ~= ""
  end,
  provider = function()
    local ok, status = pcall(function()
      return require("cxrefine").statusline()
    end)
    if not ok or type(status) ~= "string" or status == "" then
      return ""
    end
    return " " .. status:gsub("^%S+", "", 1) .. " "
  end,
  hl = function()
    return { fg = colors.cyan }
  end,
}

local M = {
  Sidekick,
  Cxrefine,
}

return M
