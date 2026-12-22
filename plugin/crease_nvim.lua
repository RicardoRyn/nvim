if vim.g.vscode then
  return
end

require("mini.misc").safely("later", function()
  require("crease").setup({
    -- where folds come from, in order of preference
    sources = { lsp = true, treesitter = true, indent = true },
    -- the Vim options set in the windows it takes over, or false for none
    options = { foldexpr = true, foldlevel = true, foldtext = true },
    -- close import blocks when a file opens
    close_imports = true,
    -- whether `zm` and `zM` close comments too; off, a key pressed on a
    -- comment closes it
    level_comments = false,
    -- draw a closed fold as a line of code; in Go, a folded error check as
    -- the one line it is
    line = { enabled = true, go_error_check = true },
    -- languages beside those built in, by filetype
    languages = {},
    -- remember what is closed in a file for the next time it is opened
    persist = {
      enabled = true,
      dir = vim.fn.stdpath("state") .. "/crease",
      -- which windows are not your view of a file
      skip_window = function(win)
        return vim.api.nvim_win_get_config(win).relative ~= ""
      end,
    },
    -- the cursor on a fold line; Vim's own hidden while it shows; whether a
    -- word motion crosses over a fold's dots where it would open the fold;
    -- whether a window made at the cursor (a hover) is moved to it
    caret = { enabled = true, hide_cursor = true, cross = false, floats = true },
    -- Reveal highlighted matches up to the matching-line limit.
    -- Above it, visit only the match the cursor lands on.
    search = { visit = true, unfold = true, limit = 1000 },
    -- the keys mapped, in Normal mode; false for none, or for any one
    keys = {
      toggle = "za",
      close = "zc",
      toggle_all = "zA",
      close_all = "zC",
      caret = {
        h = true,
        l = true,
        ["<Left>"] = true,
        ["<Right>"] = true,
        ["<BS>"] = true,
        ["<Space>"] = true,
        ["0"] = true,
        ["^"] = true,
        _ = true,
        ["<Bar>"] = true,
        ["$"] = true,
        ["<Home>"] = true,
        ["<End>"] = true,
        w = true,
        b = true,
        e = true,
        ge = true,
        W = true,
        B = false,
        E = false,
        gE = true,
        x = false,
        X = fasle,
        r = true,
        v = true,
      },
    },
    -- flash.nvim: "auto" (once it is loaded), true (load it) or false
    integrations = { flash = "auto" },
  })
end)
