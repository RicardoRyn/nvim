local active_specs = {
  -- CORE
  { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects" },
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/nvim-mini/mini.nvim" },
  { src = "https://github.com/folke/snacks.nvim" },
  -- DAP
  { src = "https://github.com/mfussenegger/nvim-dap" },
  { src = "https://github.com/igorlfs/nvim-dap-view" },
  { src = "https://github.com/mfussenegger/nvim-dap-python" },
  { src = "https://github.com/jbyuki/one-small-step-for-vimkind" }, -- PERF: 不活跃
  -- TOOLS
  { src = "https://github.com/folke/flash.nvim" },
  { src = "https://github.com/stevearc/conform.nvim" },
  { src = "https://github.com/linux-cultist/venv-selector.nvim" },
  { src = "https://github.com/MarcusSanchez/crease.nvim" },
  { src = "https://github.com/chrisgrieser/nvim-spider" },
  { src = "https://github.com/danymat/neogen" },
  { src = "https://github.com/zbirenbaum/copilot.lua" },
  { src = "https://github.com/MagicDuck/grug-far.nvim" },
  { src = "https://github.com/lervag/vimtex" },
  { src = "https://github.com/cxwx/cxrefine.nvim" },
  -- { src = "https://github.com/baggiponte/rex-navigator.nvim" },
  -- UI
  { src = "https://github.com/rebelot/heirline.nvim" },
  { src = "https://github.com/OXY2DEV/markview.nvim" },
  { src = "https://github.com/brianhuster/live-preview.nvim" },
  { src = "https://github.com/hedyhli/outline.nvim" },
  { src = "https://github.com/rachartier/tiny-cmdline.nvim" },
  -- VCS
  { src = "https://github.com/nicolasgb/jj.nvim" },
  { src = "https://github.com/julienvincent/hunk.nvim", version = "jv/3-way-merge-tool" },
  { src = "https://github.com/MunifTanjim/nui.nvim" }, -- dependency for hunk.nvim
}

local dev_specs = {
  "jj-squash-hunk.nvim",
  "translate.nvim",
  "rex-navigator.nvim", -- NOTE: Change the init.lua of rex
}
local disabled_specs = {
  -- { src = "https://github.com/nvzone/showkeys" },
  -- { src = "https://github.com/folke/lazydev.nvim" },
  -- { src = "https://github.com/justinmk/guh.nvim" },
  -- { src = "https://github.com/kevinhwang91/nvim-ufo" },
  -- { src = "https://github.com/kevinhwang91/promise-async" }, -- dependency for nvim-ufo
  -- { src = "https://tangled.org/ronshavit.com/jjannotate.nvim" },
}

local function get_names_from_spec(spec)
  local name
  if spec.name then
    name = spec.name
  else
    local src = spec.src
    name = src:match("([^/]+)$"):gsub("%.git$", "")
  end
  return name
end

local function remove_empty_plugin_dirs()
  local root = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "core", "opt")
  for _, spec in ipairs(active_specs) do
    local path = vim.fs.joinpath(root, get_names_from_spec(spec))
    local stat = vim.uv.fs_lstat(path)
    if stat and stat.type == "directory" then
      -- rmdir only succeeds if the directory is still empty.
      vim.uv.fs_rmdir(path)
    end
  end
end

remove_empty_plugin_dirs()
vim.pack.add(active_specs)

-- Clean up orphaned plugins that are no longer active and not protected by disabled_specs.
-- Dev plugins are never removed and must be cleaned up manually.
local function sync()
  local protected_names = {}
  for _, spec in ipairs(disabled_specs) do
    protected_names[get_names_from_spec(spec)] = true
  end

  local to_delete = {}
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    local name = plugin.spec.name
    if not plugin.active and not protected_names[name] then
      table.insert(to_delete, name)
    end
  end
  if #to_delete > 0 then
    vim.schedule(function()
      vim.pack.del(to_delete)
    end)
  end
end
sync()

-- Load dev plugins in pack/dev/opt.
local dev_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "dev", "opt")
for _, name in ipairs(dev_specs) do
  vim.cmd.packadd({ name, bang = true })
  local doc_dir = vim.fs.joinpath(dev_dir, name, "doc")
  if vim.fn.isdirectory(doc_dir) == 1 then
    pcall(vim.cmd.helptags, { doc_dir, magic = { file = false } })
  end
end

if not vim.g.vscode then
  vim.keymap.set("n", "<leader>Ps", "<cmd>packupdate ++offline<cr>", { desc = "Pack status" })
  vim.keymap.set("n", "<leader>Pu", "<cmd>packupdate<cr>", { desc = "Pack update" })
  vim.keymap.set("n", "<leader>PU", "<cmd>packupdate!<cr>", { desc = "Pack update (no confirmation)" })

  -- Snacks is special, load it here for debug functionality
  require("mini.misc").safely("now", function()
    require("utils.snacks_nvim")
  end)
end
