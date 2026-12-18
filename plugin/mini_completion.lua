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

      local map_multistep = require("mini.keymap").map_multistep
      map_multistep("i", "<Tab>", { "pmenu_next" })
      map_multistep("i", "<S-Tab>", { "pmenu_prev" })
      map_multistep("i", "<CR>", { "pmenu_accept", "minipairs_cr" })
      map_multistep("i", "<BS>", { "minipairs_bs" })

      ready = true
    end)

    return ready
  end,
})
