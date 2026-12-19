local M = {}

local snacks = require("snacks")

function M.yazi(dir)
  if vim.fn.executable("yazi") == 0 then
    vim.notify("yazi not found on PATH", vim.log.levels.ERROR)
    return
  end
  local chooser = vim.fn.tempname()
  local win = snacks.win({ style = "float", width = 0.9, height = 0.9, border = "rounded", enter = true })
  vim.fn.jobstart({ "yazi", "--chooser-file", chooser, dir or vim.fn.getcwd() }, {
    term = true,
    on_exit = function()
      win:close()
      local ok, files = pcall(vim.fn.readfile, chooser)
      os.remove(chooser)
      for _, f in ipairs(ok and files or {}) do
        if f ~= "" then
          vim.cmd.edit(vim.fn.fnameescape(f))
        end
      end
    end,
  })
  vim.cmd.startinsert()
end

return M
