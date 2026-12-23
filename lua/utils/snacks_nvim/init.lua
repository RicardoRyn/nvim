local indent = require("utils.snacks_nvim.indent")
local picker = require("utils.snacks_nvim.picker")
local sys = require("utils.system")

table.insert(require("snacks.image.terminal").envs(), {
  name = "rex",
  terminal = "rex",
  supported = true,
  placeholders = true,
})

require("snacks").setup({
  bigfile = { enabled = true },
  debug = { enabled = true },
  explorer = { enabled = false },
  gh = { enabled = true },
  gitbrowse = {
    open = function(url)
      if vim.fn.has("nvim-0.10") == 0 or sys.is_win then
        require("lazy.util").open(url, { system = true })
        return
      end
      vim.ui.open(url)
    end,
  },
  image = {
    enabled = true,
    math = { enabled = false },
  },
  indent = indent,
  input = { enabled = false },
  notifier = {
    enabled = true,
    timeout = 3000,
    margin = { top = 1, right = 0, bottom = 14 },
    top_down = false,
    style = "fancy",
    date_format = "%H:%M:%S",
  },
  picker = picker,
  quickfile = { enabled = true },
  scope = { enabled = true },
  scroll = { enabled = true },
  statuscolumn = { enabled = false },
  styles = { notification = { wo = { wrap = true }, border = "rounded" } },
  words = { enabled = true },
})
require("utils.snacks_nvim.debug")

-- FIND
vim.keymap.set("n", "<leader><space>", function() Snacks.picker.files() end, { desc = "Find files" })
vim.keymap.set("n", "<leader>fs", function() Snacks.picker.smart() end, { desc = "Find smart" })
vim.keymap.set("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Find recent files" })
vim.keymap.set("n", "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, { desc = "Find config files" })
vim.keymap.set("n", "<leader>fp", function() Snacks.picker.projects() end, { desc = "Find projects" })
vim.keymap.set("n", "<leader>fg", function() Snacks.picker.git_files() end, { desc = "Find git files" })
vim.keymap.set("n", "<leader>fT", function() Snacks.picker.pick("core_todos", { dirs = { vim.api.nvim_buf_get_name(0) } }) end, { desc = "Find core todos" })
vim.keymap.set("n", "<leader>ft", function() Snacks.picker.pick("all_todos", { dirs = { vim.api.nvim_buf_get_name(0) } }) end, { desc = "Find all todos" })

-- GREP
vim.keymap.set("n", "<leader>/l", function() Snacks.picker.lines() end, { desc = "Grep lines" })
vim.keymap.set("n", "<leader>/b", function() Snacks.picker.grep_buffers() end, { desc = "Grep buffers" })
vim.keymap.set({ "n", "x" }, "<leader>/w", function() Snacks.picker.grep_word() end, { desc = "Grep word" })
vim.keymap.set("n", "<leader>//", function() Snacks.picker.grep() end, { desc = "Grep" })

-- SEARCH
vim.keymap.set("n", "<leader>sb", function() Snacks.picker.buffers() end, { desc = "Search buffers" })
vim.keymap.set("n", "<leader>sc", function() Snacks.picker.commands() end, { desc = "Search commands" })
vim.keymap.set("n", "<leader>sD", function() Snacks.picker.diagnostics() end, { desc = "Search diagnostics (all)" })
vim.keymap.set("n", "<leader>sd", function() Snacks.picker.diagnostics_buffer() end, { desc = "Search diagnostics" })
vim.keymap.set("n", "<leader>sH", function() Snacks.picker.highlights() end, { desc = "Search highlights" })
vim.keymap.set("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "Search help" })
vim.keymap.set("n", "<leader>sI", function() Snacks.picker.lsp_incoming_calls() end, { desc = "Search incoming calls" })
vim.keymap.set("n", "<leader>si", function() Snacks.picker.icons() end, { desc = "Search icons" })
vim.keymap.set("n", "<leader>sJ", function() Snacks.picker.jumps() end, { desc = "Search jumps" })
vim.keymap.set("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "Search keymaps" })
vim.keymap.set("n", "<leader>sL", function() Snacks.picker.loclist() end, { desc = "Search locations" })
vim.keymap.set("n", "<leader>sl", function() Snacks.picker.lsp_config() end, { desc = "Search LSP info" })
vim.keymap.set("n", "<leader>sM", function() Snacks.picker.man() end, { desc = "Search man" })
vim.keymap.set("n", "<leader>sm", function() Snacks.picker.marks() end, { desc = "Search marks" })
vim.keymap.set("n", "<leader>sO", function() Snacks.picker.lsp_outgoing_calls() end, { desc = "Search outgoing calls" })
vim.keymap.set("n", "<leader>sP", function() Snacks.picker() end, { desc = "Search pickers" })
vim.keymap.set("n", "<leader>sp", function() Snacks.picker.spelling() end, { desc = "Search spelling" })
vim.keymap.set("n", "<leader>sr", function() Snacks.picker.resume() end, { desc = "Search resume" })
vim.keymap.set("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Search symbols (workspace)" })
vim.keymap.set("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, { desc = "Search symbols" })
vim.keymap.set("n", "<leader>sT", function() Snacks.picker.pick("core_todos") end, { desc = "Search core todos" })
vim.keymap.set("n", "<leader>st", function() Snacks.picker.pick("all_todos") end, { desc = "Search all todos" })
vim.keymap.set("n", "<leader>su", function() Snacks.picker.undo() end, { desc = "Search undotree" })
vim.keymap.set("n", "<leader>sv", function() Snacks.picker.cliphist() end, { desc = "Search clipboard history" })
vim.keymap.set("n", "<leader>sx", function() Snacks.picker.qflist() end, { desc = "Search qflist" })
vim.keymap.set("n", '<leader>s"', function() Snacks.picker.registers() end, { desc = "Search registers" })
vim.keymap.set("n", '<leader>s.', function() Snacks.scratch.select() end, { desc = "Search scratch" })
vim.keymap.set("n", '<leader>s/', function() Snacks.picker.search_history() end, { desc = "Search history" })
vim.keymap.set("n", "<leader>.", function() Snacks.scratch() end, { desc = "Scratch" })
vim.keymap.set({ "n", "v" }, "<leader>s:", function() Snacks.picker.command_history() end, { desc = "Search command history" })
vim.keymap.set("n", "<leader>y", function() local dir = vim.fn.expand("%:p:h") require("utils.snacks_nvim.yazi").yazi(vim.fn.isdirectory(dir) == 1 and dir or nil) end, { desc = "Yazi" })
vim.keymap.set("n", "<leader>z", function() Snacks.picker.zoxide() end, { desc = "Zoxide" })
vim.keymap.set("n", "<leader>tz", function() Snacks.picker.zoxide({ confirm = "tcd" }) end, { desc = "Tab zoxide" })

-- LSP
vim.keymap.set("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Snacks goto definition" })
vim.keymap.set("n", "gD", function() Snacks.picker.lsp_declarations() end, { desc = "Snacks goto declaration" })
vim.keymap.set("n", "<leader>lr", function() Snacks.picker.lsp_references() end, { nowait = true, desc = "Snacks goto references" })
vim.keymap.set("n", "<leader>li", function() Snacks.picker.lsp_implementations() end, { desc = "Snacks goto implementation" })
vim.keymap.set("n", "<leader>lt", function() Snacks.picker.lsp_type_definitions() end, { desc = "Snacks goto type definition" })

-- GITHUB
vim.keymap.set("n", "<leader>ghi", function() Snacks.picker.gh_issue() end, { desc = "GitHub Issues (open)" })
vim.keymap.set("n", "<leader>ghI", function() Snacks.picker.gh_issue({ state = "all" }) end, { desc = "GitHub Issues (all)" })
vim.keymap.set("n", "<leader>ghp", function() Snacks.picker.gh_pr() end, { desc = "GitHub Pull Requests (open)" })
vim.keymap.set("n", "<leader>ghP", function() Snacks.picker.gh_pr({ state = "all" }) end, { desc = "GitHub Pull Requests (all)" })

-- TERMINAL
vim.keymap.set({ "n", "t" }, "<C-/>", function() Snacks.terminal(nil, { win = { height = 0.3, position = "bottom" } }) end, { desc = "Open Terminal" })
vim.keymap.set({ "n", "t" }, "<C-_>", function() Snacks.terminal(nil, { win = { height = 0.3, position = "bottom" } }) end, { desc = "Open Terminal" })
vim.keymap.set("n", "<leader>tt", function() Snacks.terminal(nil, { win = { height = 0.3, position = "bottom" } }) end, { desc = "Terminal bottom" })
vim.keymap.set("n", "<leader>tv", function() Snacks.terminal(nil, { win = { position = "right" } }) end, { desc = "Terminal split" })
vim.keymap.set("n", "<leader>tf", function() Snacks.terminal(nil, { win = { position = "float" } }) end, { desc = "Terminal float" })

-- UI
vim.keymap.set("n", "<leader>nn", function() Snacks.notifier.show_history() end, { desc = "Notification" })
vim.keymap.set("n", "<leader>nm", "<cmd>messages<cr>", { desc = "Messages" })
vim.keymap.set("n", "<leader>un", function() Snacks.notifier.hide() end, { desc = "Notifications dismiss" })
vim.keymap.set("n", "<leader>uc", function() Snacks.picker.colorschemes() end, { desc = "Select colorschemes" })

-- DEV
vim.keymap.set({ "n", "v" }, "<leader>Dr", function() Snacks.debug.run() end, { desc = "Snacks run lua" })
vim.keymap.set({ "n", "v" }, "<leader>Dm", function() Snacks.debug.metrics() end, { desc = "Snacks metrics" })
vim.keymap.set("n", "<leader>Ds", function()
  local input = vim.fn.input("Enter value to measure: ")
  if input == "" then
    vim.notify("Cancelled or empty input", vim.log.levels.WARN)
    return
  end
  local num = tonumber(input)
  if num == nil then
    vim.notify("Invalid number: " .. input, vim.log.levels.ERROR)
    return
  end
  local measured = Snacks.debug.size(num)
  vim.notify(measured)
end, { desc = "Snacks size" })

-- TOGGLE
Snacks.toggle.animate():map("<leader>ua", { desc = "Toggle animate" })
Snacks.toggle.option("background", { off = "light", on = "dark", name = "background" }):map("<leader>ub", { desc = "Toggle backgound" })
Snacks.toggle.diagnostics( {name = "diagnostics"} ):map("<leader>ud", { desc = "Toggle diagnostics" })
Snacks.toggle.dim():map("<leader>uD", { desc = "Toggle dim" })
Snacks.toggle.inlay_hints({ name = "inlay hints" }):map("<leader>uh", { desc = "Toggle hints" })
Snacks.toggle.indent():map("<leader>ui", { desc = "Toggle indent" })
Snacks.toggle.option("relativenumber", { name = "relative number" }):map("<leader>ul", { desc = "Toggle relativenumber" })
Snacks.toggle.line_number({ name = "number" }):map("<leader>uL", { desc = "Toggle line number" })
Snacks.toggle.scroll():map("<leader>uS", { desc = "Toggle scroll" })
Snacks.toggle.treesitter():map("<leader>ut", { desc = "Toggle treesitter" })
Snacks.toggle.words():map("<leader>uW", { desc = "Toggle word" })
Snacks.toggle.option("wrap", { name = "wrap" }):map("<leader>uw", { desc = "Toggle warp" })
Snacks.toggle.zoom():map("<leader>uz", { desc = "Toggle zoom" })
Snacks.toggle.zen():map("<leader>uZ", { desc = "Toggle zen" })

Snacks.toggle({
  id = "csv_view",
  name = "CSV view",
  -- Do not notify Enable/Disabled when not a CSV buffer, let the guard in set handle it
  notify = false,
  get = function()
    return require("utils.csv_view.state").is_enabled()
  end,
  set = function(state)
    local csv_state = require("utils.csv_view.state")
    if not csv_state.is_csv_like() then
      Snacks.notify.warn("Not a **CSV** buffer", { title = "CSV view", once = true })
      return
    end
    require("utils.csv_view")[state and "enable" or "disable"]()
    Snacks.notify(
      (state and "Enabled" or "Disabled") .. " **CSV view**",
      { title = "CSV view", level = state and vim.log.levels.INFO or vim.log.levels.WARN }
    )
  end,
}):map("<leader>uC", { desc = "Toggle CSV view" })

local function copilot_auto_trigger_enabled()
  local per_buf = vim.b.copilot_suggestion_auto_trigger
  if per_buf ~= nil then
    return per_buf
  end
  local ok, val = pcall(function()
    return require("copilot.config").suggestion.auto_trigger
  end)
  return ok and val == true
end
Snacks.toggle({
  id = "copilot_auto_trigger",
  name = "Copilot auto trigger",
  notify = false,
  get = copilot_auto_trigger_enabled,
  set = function(state)
    if not require("copilot").setup_done then
      Snacks.notify.warn("Copilot has not been set up yet", { title = "Copilot", once = true })
      return
    end

    -- there is only toggle function in upstream
    if state ~= copilot_auto_trigger_enabled() then
      require("copilot.suggestion").toggle_auto_trigger()
    end

    Snacks.notify(
      (state and "Enabled" or "Disabled") .. " **Copilot auto trigger**",
      { title = "Copilot", level = state and vim.log.levels.INFO or vim.log.levels.WARN }
    )
  end,
})
