if vim.g.vscode then
  return
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("SetupFileCompletion", { clear = true }),
  callback = function(args)
    if vim.bo[args.buf].buftype ~= "" or vim.bo[args.buf].filetype == "" then
      return
    end
    local ready = false

    require("mini.misc").safely("now", function()
      require("utils.snippets").ensure_snippets()
      require("mini.completion").setup()

      ready = true
    end)

    return ready
  end,
})
