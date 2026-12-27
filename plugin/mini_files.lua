if vim.g.vscode then
  return
end

require("utils.lazy").register({
  setup = function()
    local MiniFilesExts = require("utils.mini_nvim.mini_files")
    local MiniFiles = require("mini.files")

    MiniFiles.setup({
      content = {
        filter = MiniFilesExts.filter_hide,
      },
      mappings = {
        go_in = "K",
        go_in_plus = "L",
        go_out = "J",
        go_out_plus = "H",
        synchronize = "<CR>",
      },
      options = {
        permanent_delete = false,
      },
    })

    local group = vim.api.nvim_create_augroup("SetupMiniFilesExts", { clear = true })
    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "MiniFilesBufferCreate",
      callback = function(args)
        MiniFilesExts.setup_keymaps(args.data.buf_id)
      end,
    })

    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "MiniFilesBufferUpdate",
      callback = function(args)
        MiniFilesExts.update_jj_status(args.data.buf_id)
      end,
    })

    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "MiniFilesExplorerOpen",
      callback = function()
        local trash = MiniFilesExts.trash_dir()
        vim.fn.mkdir(trash, "p")
        -- Bookmarks only accept an existing directory.
        MiniFiles.set_bookmark("t", trash, { desc = "Trash" })
      end,
    })

    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "MiniFilesExplorerClose",
      callback = MiniFilesExts.reset_state,
    })

    require("utils.mini_nvim.files_image_preview").setup(MiniFiles, group)
    require("utils.mini_nvim.files_clue").setup()
  end,

  -- mini.files is only loaded by these keys, so the default
  -- `options.use_as_default_explorer = true` never takes effect for `nvim .`
  -- or `:e <directory>`; those keep using Neovim's built-in directory browser.
  -- stylua: ignore
  keys = {
    { "n", "<leader>ee", function() if MiniFiles.close() == nil then MiniFiles.open() end end, { desc = "Files" } },
    { "n", "<leader>ef", function() if MiniFiles.close() == nil then MiniFiles.open(vim.api.nvim_buf_get_name(0)) end end, { desc = "Files in current folder" } },
  },
})
