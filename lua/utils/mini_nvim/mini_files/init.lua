-- mini.files extensions. Submodules:
--   entries  - actions on the entry under the cursor
--   dotfiles - dotfile filter and its session state
--   windows  - target window splits and preview
--   sort     - `gs` sorting modes
--   jj       - jj status marks
local dotfiles = require("utils.mini_nvim.mini_files.dotfiles")
local entries = require("utils.mini_nvim.mini_files.entries")
local jj = require("utils.mini_nvim.mini_files.jj")
local sort = require("utils.mini_nvim.mini_files.sort")
local windows = require("utils.mini_nvim.mini_files.windows")

local M = {}

-- Public surface used outside explorer buffers (see `plugin/mini_files.lua`)
M.filter_hide = dotfiles.filter_hide
M.reset_state = dotfiles.reset
M.update_jj_status = jj.update
M.toggle_jj_status = jj.toggle

--- Directory used by mini.files when `options.permanent_delete = false`.
function M.trash_dir()
  return vim.fs.joinpath(vim.fn.stdpath("data"), "mini.files/trash")
end

--- Setup keymaps for MiniFiles buffer
function M.setup_keymaps(buf_id)
  local map = function(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = buf_id, desc = desc })
  end

  -- Navigation and utility
  map("+", entries.set_cwd, "Set cwd")
  map("g.", dotfiles.toggle, "Toggle dotfiles")
  map("gX", entries.ui_open, "OS open")
  map("gs", sort.choose_sort, "Sort by: d/m/s/e")
  map("gj", jj.toggle, "Toggle jj status")
  map("<leader>cc", entries.yank_path, "Copy absolute path")
  map("<leader>cd", entries.yank_dir, "Copy directory path")
  map("<leader>cf", entries.yank_fname, "Copy file name")
  map("<leader>cn", entries.yank_fname_no_ext, "Copy file name without extension")
  map("<leader>cr", entries.yank_relpath, "Copy relative path")
  map("<C-p>", windows.toggle_preview, "Toggle preview")

  windows.map_split(buf_id, "<C-s>", "belowright vertical")
  windows.map_split(buf_id, "_", "belowright horizontal")
  windows.map_split(buf_id, "<C-t>", "tab")
end

return M
