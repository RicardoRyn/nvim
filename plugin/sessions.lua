if vim.g.vscode then
  return
end

local temp_file_patterns = {
  "editor.-%.jjdescription$", -- jj describe/commit
  "aicommit2%-%d+%-%x+%.txt$", -- aicommit2
  "^guh://", -- huh
}

local special_mode = require("utils.special_mode")

local session_dir = vim.fs.joinpath(vim.fn.stdpath("state"), "sessions")
vim.fn.mkdir(session_dir, "p")
local fname = vim.fn.substitute(vim.fn.getcwd(), "[/\\\\:]", "%%", "g") .. ".vim"
local session_file = vim.fs.joinpath(session_dir, fname)

local function is_temp_file(name)
  for _, pattern in ipairs(temp_file_patterns) do
    if name:match(pattern) then
      return true
    end
  end
  return false
end

local function close_temp_buffers()
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if is_temp_file(vim.api.nvim_buf_get_name(bufnr)) then
      pcall(vim.api.nvim_buf_delete, bufnr, { force = true })
    end
  end
end

local function cleanup_temp_files()
  -- remove file from args
  local argv = vim.fn.argv()
  for i = #argv, 1, -1 do
    vim.cmd("argdelete " .. argv[i])
  end

  close_temp_buffers()
end

local augroup = vim.api.nvim_create_augroup("SetupSession", { clear = true })

vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  nested = true,
  callback = function()
    if special_mode.is_active() then
      return
    end
    if vim.fn.argc() == 0 and vim.fn.filereadable(session_file) == 1 then
      vim.cmd("source " .. vim.fn.fnameescape(session_file))
      close_temp_buffers() -- drop temp buffers restored from older session files
    end
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = augroup,
  nested = true, -- Let :mksession trigger SessionWritePre.
  callback = function()
    if special_mode.is_active() then
      return
    end
    cleanup_temp_files() -- drop commit-message temp files before saving session
    vim.cmd("mksession! " .. vim.fn.fnameescape(session_file))
  end,
})
