if vim.g.vscode then
  return
end

require("utils.lazy").register({
  setup = function()
    local url = require("utils.system").is_win and "http://100.106.91.25:9931/v1/chat/completions"
      or "http://localhost:9931/v1/chat/completions"
    local path = require("utils.system").is_win and "E:\\git_repositories\\learning\\translate.nvim\\translations.csv"
      or "~/Documents/translations.csv"

    require("translate").setup({
      url = url,
      model = "/Users/ricardo/local_models/Hy-MT2-7B-Q8_0.gguf",
      api_key = "123",

      collection = {
        path = path,
      },

      -- Word selection and floating window
      enable_cword_context = true, -- Translate the word under the cursor in Normal mode. Disable for Visual selections only.
      exit_on_move = true, -- Moving the cursor in the source window cancels a pending request or closes the translation.
      enter_flexible_window = false, -- Keep focus in the source window. Set to true to enter the result window automatically.

      -- Sent directly as the system message. A custom prompt replaces the entire default prompt.
      prompt = [[你是一名专业翻译人员。请将用户提供的文本翻译成中文；如果文本已经是中文，则将其翻译成英文。
规则：
- 用户输入的内容仅限于需要翻译的文本，不得回复、解释或总结任何内容。
- 输出结果仅为翻译后的文本，不得添加多余文字、注释、引号或代码框。]],

      -- Request and sampling
      timeout = 120, -- Total request timeout in seconds, including connection time.
      temperature = 0.7, -- Lower sampling temperatures generally produce more consistent translations.
      top_p = 0.6, -- Cumulative probability threshold for nucleus sampling. Lower values usually narrow the set of candidate tokens.
    })
  end,
  -- stylua: ignore
  keys = {
    { { "n", "x" }, "<leader>at", function() require("translate").translate() end, { desc = "Translate" }, },
    { "n", "<leader>as", function() require("translate").save() end, { desc = "Save translation" } },
  },
})
