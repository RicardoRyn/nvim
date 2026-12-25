-- Global LSP setup: which servers to enable, diagnostics, and keymaps.
--
-- Per-server overrides belong in after/lsp/<lsp_name>.lua, merged after the
-- nvim-lspconfig defaults. For example:
--
-- ```lua
-- local lsp_name = "lua_ls"
--
-- local default = dofile(vim.fn.stdpath("data") .. "/site/pack/core/opt/nvim-lspconfig/lsp/" .. lsp_name .. ".lua")
--
-- local custom = {
--   settings = {
--     Lua = {
--       workspace = {
--         library = { vim.env.VIMRUNTIME },
--         checkThirdParty = false,
--       },
--     },
--   },
-- }
--
-- local final = vim.tbl_deep_extend("force", default, custom)
--
-- return final
-- ```
--
-- > Replace lua_ls with the server you want to configure and keep only the
-- > fields you want to override. Missing fields inherit the defaults. Dict fields
-- > (settings) are deep-merged; list fields (filetypes, cmd, root_markers) are
-- > replaced, so build the full list when overriding one.

vim.lsp.enable({
  "lua_ls",
  "pyright",
  "bashls",
  "marksman",
  "rust_analyzer",
  "texlab",
})

vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = false,
  underline = true,
  update_in_insert = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = require("utils.icons").diagnostics.error,
      [vim.diagnostic.severity.WARN] = require("utils.icons").diagnostics.warn,
      [vim.diagnostic.severity.INFO] = require("utils.icons").diagnostics.info,
      [vim.diagnostic.severity.HINT] = require("utils.icons").diagnostics.hint,
    },
  },
})
vim.g.diagnostics_visible = true

-- stylua: ignore
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local buf = args.buf
    vim.keymap.set("i", "<C-k>", function() vim.lsp.buf.signature_help() end, { buffer = buf, desc = "Show signature help" })
    vim.keymap.set("n", "<leader>la", function() vim.lsp.buf.code_action() end, { buffer = buf, desc = "LSP code action" })
    vim.keymap.set("n", "<leader>ld", function() vim.diagnostic.open_float() end, { buffer = buf, desc = "LSP diagnostics" })
    vim.keymap.set("n", "<leader>ln", function() vim.lsp.buf.rename() end, { buffer = buf, desc = "LSP rename" })
    vim.keymap.set("n", "<leader>lx", function() vim.lsp.codelens.run() end, { buffer = buf, desc = "LSP codelens" })
    vim.keymap.set("n", "<leader>lR", function()
      vim.notify("Restarting LSP...", vim.log.levels.INFO)
      vim.cmd("lsp restart")
      vim.notify("LSP restarted", vim.log.levels.INFO)
    end, { buffer = buf, desc = "LSP restart" })
  end,
})
