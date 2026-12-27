-- mini.pick extensions. Submodules:
--   preview    - side preview window
--   grep_todo  - project-wide TODO-like grep picker
--   icons      - icon picker
--   lsp        - LSP clients inspector
local grep_todo = require("utils.mini_nvim.mini_pick.grep_todo")
local icons = require("utils.mini_nvim.mini_pick.icons")
local lsp = require("utils.mini_nvim.mini_pick.lsp")
local preview = require("utils.mini_nvim.mini_pick.preview")

local M = {}

-- Public surface used outside this module (see `plugin/mini_pick.lua`)
M.preview = preview
M.grep_todo = grep_todo.run
M.pick_icons = icons.pick
M.pick_lsp_info = lsp.pick

return M
