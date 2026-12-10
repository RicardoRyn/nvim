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
    })

    local group = vim.api.nvim_create_augroup("SetupMiniFilesExts", { clear = true })
    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "MiniFilesBufferCreate",
      callback = function(args)
        MiniFilesExts.setup_keymaps(args.data.buf_id)
      end,
    })

    require("utils.mini_nvim.files_image_preview").setup(MiniFiles, group)
    require("utils.mini_nvim.files_clue").setup()
  end,
  -- stylua: ignore
  keys = {
    { "n", "<leader>ee", function() MiniFiles.open() end, { desc = "Files" } },
    { "n", "<leader>ef", function() MiniFiles.open(vim.api.nvim_buf_get_name(0)) end, { desc = "Files in current folder" } },
  },
})
