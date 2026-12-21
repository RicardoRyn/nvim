local colors = require("utils.heirline.colors")

vim.g.heirline_jjlog_bg = colors.blue

local git_branch_cache = {}

local function get_buf_path()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    path = (vim.uv or vim.loop).cwd()
  end
  return path
end

local function get_git_root()
  return vim.fs.root(get_buf_path(), ".git")
end

local function git_output(root, args)
  local command = { "git", "-C", root }
  vim.list_extend(command, args)

  local output = vim.fn.systemlist(command)
  if vim.v.shell_error ~= 0 or not output[1] then
    return nil
  end

  local result = vim.trim(output[1])
  return result ~= "" and result or nil
end

local function get_git_branch()
  local root = get_git_root()
  if not root then
    return nil
  end

  local now = (vim.uv or vim.loop).hrtime()
  local cached = git_branch_cache[root]
  if cached and now - cached.time < 2 * 1e9 then
    return cached.branch
  end

  local branch = git_output(root, { "branch", "--show-current" })
    or git_output(root, { "rev-parse", "--short", "HEAD" })

  git_branch_cache[root] = { branch = branch, time = now }
  return branch
end

local function jj_bg_color()
  local status = vim.b.jj_status
  if status == nil then
    return colors.gray
  end
  if status.conflict or status.divergent or status.immutable then
    return colors.diag_error
  end
  if status.empty then
    return colors.git_add
  end
  return colors.diag_warn
end

local JJ_module = {
  condition = function()
    return vim.b.jj_status ~= nil
  end,
  provider = function()
    local text = vim.b.jj_status_string
    if text == nil or text == "" then
      return ""
    end
    return " " .. text .. " "
  end,
}

local git_module = {
  condition = function(self)
    if vim.b.jj_status ~= nil then
      return false
    end
    self.git_branch = get_git_branch()
    return self.git_branch ~= nil
  end,
  provider = function(self)
    return "  " .. self.git_branch
  end,
}

local M = {
  init = function(self)
    self.hl_color = { fg = "black", bg = jj_bg_color() }
    vim.g.heirline_jjlog_bg = self.hl_color.bg
  end,
  hl = function(self)
    return self.hl_color
  end,
  JJ_module,
  git_module,
}

return M
