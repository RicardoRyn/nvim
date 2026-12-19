local M = {}
local snippets_ready = false

function M.ensure_snippets()
  if snippets_ready then
    return
  end
  local snippets = require("mini.snippets")
  snippets.setup({
    snippets = { snippets.gen_loader.from_lang() },
    expand = {
      -- do not show virtual placeholder for empty tabstop (•/∎),
      -- but keep <C-h>/<C-l> jump and <C-c> stop
      insert = function(snippet)
        return snippets.default_insert(snippet, { empty_tabstop = "", empty_tabstop_final = "" })
      end,
    },
  })
  snippets.start_lsp_server()
  snippets_ready = true
end

return M
