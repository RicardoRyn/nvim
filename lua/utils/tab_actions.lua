local M = {}

local function save_names()
  local tabs = vim.api.nvim_list_tabpages()
  local names = {}
  for i, handle in ipairs(tabs) do
    local name = vim.t[handle].tab_name
    if name then
      names[tostring(i)] = name
    end
  end
  vim.g.TabNames = vim.json.encode(names)
end

local function restore_names()
  local raw = vim.g.TabNames
  if not raw then
    return
  end
  local ok, names = pcall(vim.json.decode, raw)
  if not ok or type(names) ~= "table" then
    return
  end
  local tabs = vim.api.nvim_list_tabpages()
  for i_str, name in pairs(names) do
    local i = tonumber(i_str)
    if i and tabs[i] then
      vim.t[tabs[i]].tab_name = name
    end
  end
end

function M.rename()
  local name = vim.fn.input("Tab rename: ")
  vim.t.tab_name = name ~= "" and name or nil
  save_names()
end

function M.setup()
  local group = vim.api.nvim_create_augroup("TabNamePersist", { clear = true })
  vim.api.nvim_create_autocmd("SessionWritePre", { group = group, callback = save_names })
  vim.api.nvim_create_autocmd("SessionLoadPost", { group = group, callback = restore_names })
end

return M
