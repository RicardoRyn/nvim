if vim.g.vscode then
  return
end

if require("utils.system").is_win then
  vim.g.vimtex_view_method = "general"
  vim.g.vimtex_view_general_viewer = "SumatraPDF.exe"
  vim.g.vimtex_view_general_options = "-forward-search @tex @line @pdf"
  vim.g.vimtex_syntax_enabled = 0
else
  vim.g.vimtex_view_method = "skim"
  vim.g.vimtex_syntax_enabled = 0
  vim.g.vimtex_compiler_latexmk = {
    options = { "-synctex=1" },
  }
end

-- Show keymap desc for vimtex mappings in mini.clue.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  callback = function(args)
    for _, mode in ipairs({ "n", "x", "o" }) do
      for _, map in ipairs(vim.api.nvim_buf_get_keymap(args.buf, mode)) do
        local name = map.rhs and map.rhs:match("<[Pp]lug>%((vimtex%-[^%)]+)%)")
        if name and (map.desc == nil or map.desc == "") then
          vim.keymap.set(mode, map.lhs, map.rhs, {
            buffer = args.buf,
            remap = true,
            desc = name:sub(#"vimtex-" + 1):gsub("-", " "),
            nowait = map.nowait == true or map.nowait == 1,
            silent = map.silent == true or map.silent == 1,
            expr = map.expr == true or map.expr == 1,
          })
        end
      end
    end
  end,
})
