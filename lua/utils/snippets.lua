local M = {}
local snippets_ready = false

function M.ensure_snippets()
  if snippets_ready then
    return
  end
  local snippets = require("mini.snippets")
  snippets.setup({ snippets = { snippets.gen_loader.from_lang() } })
  snippets.start_lsp_server()
  snippets_ready = true
end

return M
