if vim.g.vscode then
  return
end

-- Apply (= squash into @-) is mapped in plugin/mini_diff.lua as <leader>ga via
-- MiniDiff.operator("apply"), which routes through the jj source's apply_hunks
-- -> require("jj_squash_hunk").apply_hunks. That gives operator form
-- (<leader>ga + ih/ip/...), visual selection and `.` repeat.
--
-- The standalone command is still available: :JJSquashHunk (with optional range).

-- vim.keymap.set("n", "<leader>ga", "<cmd>JJSquashHunk<cr>", { desc = "Squash hunk" })
-- vim.keymap.set("x", "<leader>ga", ":JJSquashHunk<cr>", { desc = "Squash selection" })
