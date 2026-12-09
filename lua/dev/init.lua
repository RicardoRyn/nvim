local names = {
  "jj-squash-hunk.nvim",
  "rex-navigator.nvim",
}

local dev_path
if require("utils.system").is_win then
  dev_path = "E:/git_repositories/nvim_dev/"
else
  dev_path = "~/repositories/nvim_dev/"
end

for _, name in ipairs(names) do
  local path = vim.fn.expand(dev_path .. name)
  if vim.uv.fs_stat(path) == nil then
    vim.notify("Dev plugin not found: " .. path, vim.log.levels.WARN, { title = "dev" })
  else
    vim.opt.runtimepath:append(path)
    -- safely 捕获加载错误并以警告通知展示
    require("mini.misc").safely("now", function()
      require("dev." .. name:gsub("[%.%-]", "_"))
    end)
  end
end
