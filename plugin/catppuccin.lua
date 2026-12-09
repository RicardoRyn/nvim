if vim.g.vscode then
  return
end

require("mini.misc").safely("now", function()
  require("catppuccin").setup({
    flavour = "auto", -- latte, frappe, macchiato, mocha, auto
    background = {
      light = "latte",
      dark = "mocha",
    },
    -- transparent_background = true,
    -- float = {
    --   transparent = true, -- enable transparent floating windows
    --   solid = true, -- use solid styling for floating windows, see |winborder|
    -- },
    auto_integrations = true,
  })

  vim.cmd.colorscheme("catppuccin")
  if vim.o.background == "light" then
    vim.api.nvim_set_hl(0, "CursorLine", { bg = "#dddddd" })
  end
end)
