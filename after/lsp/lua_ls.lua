local lsp_name = "lua_ls"

local default = dofile(vim.fn.stdpath("data") .. "/site/pack/core/opt/nvim-lspconfig/lsp/" .. lsp_name .. ".lua")

local custom = {
  settings = {
    Lua = {
      workspace = {
        library = { vim.env.VIMRUNTIME },
        checkThirdParty = false,
      },
    },
  },
}

local final = vim.tbl_deep_extend("force", default, custom)

return final
