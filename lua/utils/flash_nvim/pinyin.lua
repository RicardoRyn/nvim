-- Han character -> pinyin codes, loaded once from pinyin.tsv on first use.
-- Data provenance and license: see README.md in this directory.

local M = {}

---@type table<string, string[]>?
local dict

---@return table<string, string[]>
function M.get()
  if dict then
    return dict
  end
  local path = vim.api.nvim_get_runtime_file("lua/utils/flash_nvim/pinyin.tsv", false)[1]
  assert(path, "pinyin.tsv not found on runtimepath")
  dict = {}
  for line in io.lines(path) do
    local char, code = line:match("^(.-)\t(.+)$")
    if char then
      local codes = dict[char]
      if codes then
        codes[#codes + 1] = code
      else
        dict[char] = { code }
      end
    end
  end
  return dict
end

return M