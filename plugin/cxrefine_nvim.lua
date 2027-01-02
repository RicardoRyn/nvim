if vim.g.vscode then
  return
end

require("utils.lazy").register({
  setup = function()
    require("cxrefine").setup({
      url = "http://localhost:3425", -- no trailing '/'
      model = "group/deepseek-flash",
      api_key = "magpie",
      timeout = 90, -- curl --max-time, seconds
      max_bytes = 30000, -- whole-buffer check cap; larger buffers ask for a selection
      explain_context = 300, -- reserved (explain currently sends original/replacement/reason)
    })

    local function pick_fg(name, fallback)
      local h = vim.api.nvim_get_hl(0, { name = name, link = false })
      return (h and h.fg) or fallback
    end
    vim.api.nvim_set_hl(0, "CxRefineAdd", { fg = pick_fg("MiniDiffSignAdd", 0x9CCC65), bold = true })
    vim.api.nvim_set_hl(0, "CxRefineDel", { fg = pick_fg("MiniDiffSignDelete", 0xE57373), strikethrough = true })
  end,
  keys = {
    { { "n", "x" }, "<leader>ar", "<Plug>(CxRefineCheck)", { desc = "cxRefine check" } },
    { "n", "<leader>as", "<Plug>(CxRefineShow)", { desc = "cxRefine show" } },
    { "n", "<leader>an", "<Plug>(CxRefineNext)", { desc = "cxRefine next" } },
    { "n", "<leader>ap", "<Plug>(CxRefinePrevious)", { desc = "cxRefine prev" } },
    { "n", "<leader>aa", "<Plug>(CxRefineApply)", { desc = "cxRefine apply" } },
    { "n", "<leader>aA", "<Plug>(CxRefineApplyAll)", { desc = "cxRefine apply all" } },
    { "n", "<leader>ad", "<Plug>(CxRefineDismiss)", { desc = "cxRefine dismiss" } },
    { "n", "<leader>ac", "<Plug>(CxRefineCancel)", { desc = "cxRefine cancel" } },
    { "n", "<leader>ax", "<Plug>(CxRefineClear)", { desc = "cxRefine clear" } },
    { "n", "]e", "<Plug>(CxRefineNext)", { desc = "cxRefine next" } },
    { "n", "[e", "<Plug>(CxRefinePrevious)", { desc = "cxRefine prev" } },
  },
})
