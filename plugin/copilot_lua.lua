if vim.g.vscode then
  return
end

require("mini.misc").safely("event:InsertEnter", function()
  require("copilot").setup({
    suggestion = {
      enabled = true,
      auto_trigger = true,
      hide_during_completion = false,
      keymap = {
        accept = "<C-y>",
        accept_word = "<C-w>",
        accept_line = false,
        next = false,
        prev = false,
        dismiss = "<Esc>",
      },
    },
    nes = { enabled = false },
  })

  Snacks.toggle.get("copilot_auto_trigger"):map("<leader>aC", { desc = "Toggle Copilot auto trigger" })
end)
