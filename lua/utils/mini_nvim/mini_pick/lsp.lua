-- Inspector for the running LSP clients.
local M = {}

local function preview(buf_id, item)
  local lines = {}
  local add = function(s) lines[#lines + 1] = s end
  local add_sep = function() add(string.rep("─", 50)) end

  local scope = item and item.scope
  if scope == "client" or scope == "info" then
    local c = item.client
    add("Name:              " .. c.name)
    add("ID:                " .. tostring(c.id))
    add("Root Dir:          " .. (c.root_dir or "(none)"))
    add("Cmd:               " .. (type(c.config.cmd) == "table" and table.concat(c.config.cmd, " ") or tostring(c.config.cmd or "(none)")))
    add("Offset Encoding:   " .. (c.offset_encoding or "utf-16"))
    local bufs = vim.tbl_keys(c.attached_buffers or {})
    add("Attached Buffers:  " .. #bufs)
    if c.initialized ~= nil then
      add("Initialized:       " .. tostring(c.initialized))
    end
    if c.workspace_folders then
      add("Workspace Folders:")
      for _, wf in ipairs(c.workspace_folders) do
        add("  - " .. (wf.name or "") .. "  " .. (wf.uri or ""))
      end
    end
  elseif scope == "buffers" then
    local c = item.client
    for bufnr in pairs(c.attached_buffers or {}) do
      local name = vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_get_name(bufnr) or "(invalid)"
      local ft = vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].filetype or "?"
      add(string.format("[%d] %s  (%s)", bufnr, name ~= "" and name or "(unnamed)", ft))
    end
    if #lines == 0 then add("(no attached buffers)") end
  elseif scope == "capabilities" then
    local c = item.client
    local caps = c.server_capabilities or {}
    local sorted = vim.tbl_keys(caps)
    table.sort(sorted)
    for _, key in ipairs(sorted) do
      local val = caps[key]
      local status = (val == false) and "✗" or "✓"
      if type(val) == "table" and not vim.tbl_isempty(val) then
        local s = vim.inspect(val, { indent = "  ", newline = "\n", depth = 2 })
        add(status .. " " .. key .. ": " .. s:gsub("\n", "\n    "))
      else
        add(status .. " " .. key)
      end
    end
    if #lines == 0 then add("(no capabilities)") end
  elseif scope == "config" then
    local c = item.client
    local cfg = c.config or {}
    for _, key in ipairs({ "cmd", "handlers", "init_options", "settings" }) do
      if cfg[key] ~= nil then
        add(key .. ":")
        add_sep()
        local s = vim.inspect(cfg[key], { indent = "  ", newline = "\n", depth = 4 })
        for line in s:gmatch("[^\n]+") do add("  " .. line) end
        add("")
      end
    end
    if #lines == 0 then add("(no config)") end
  end

  vim.api.nvim_buf_set_lines(buf_id, 0, -1, false, lines)
end

local function choose_client(client_item)
  local client = client_item.client
  local items = {
    { text = "Overview              " .. client.name .. " (id=" .. client.id .. ")", scope = "info", client = client },
    { text = "Attached Buffers      " .. #vim.tbl_keys(client.attached_buffers or {}), scope = "buffers", client = client },
    { text = "Server Capabilities   " .. #vim.tbl_keys(client.server_capabilities or {}), scope = "capabilities", client = client },
    { text = "Client Config", scope = "config", client = client },
  }
  MiniPick.start({
    source = {
      items = items,
      name = "LSP: " .. client.name,
      preview = preview,
      choose = function() end,
    },
  })
end

function M.pick()
  local clients = vim.lsp.get_clients()
  if not clients or vim.tbl_isempty(clients) then
    vim.notify("No LSP clients running", vim.log.levels.INFO)
    return
  end
  local items = {}
  for _, c in ipairs(clients) do
    local bufs = vim.tbl_keys(c.attached_buffers or {})
    items[#items + 1] = {
      text = c.name .. "  (id=" .. c.id .. ", buffers=" .. #bufs .. ")  " .. (c.root_dir or ""),
      client = c,
      scope = "client",
    }
  end
  MiniPick.start({
    source = {
      items = items,
      name = "LSP Clients",
      preview = preview,
      choose = choose_client,
    },
  })
end

return M
