-- Thin layer over the rex CLI: locate the executable and run it asynchronously
local M = {}

local FALLBACK = vim.fn.expand(
  "~/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
)

local TIMEOUT_MS = 5000

M.FLAVOR = "sh.pluk.markdown.page"

--- Prefer rex from PATH, else the executable that ships with the Rex server
---@return string|nil
function M.find()
  local exe = vim.fn.exepath("rex")
  if exe ~= "" then
    return exe
  end
  if vim.fn.executable(FALLBACK) == 1 then
    return FALLBACK
  end
  return nil
end

--- Run one rex command asynchronously; must be called inside a vim.async task
---@return string|nil, string|nil stdout, error message
local function run(rex, args)
  local cmd = vim.list_extend({ rex }, args)
  local res = vim.async.await(function(cb)
    return vim.system(cmd, { text = true, timeout = TIMEOUT_MS }, cb)
  end)
  if res.code ~= 0 then
    local err = vim.trim(res.stderr or "")
    return nil, err ~= "" and err or ("rex exited with code %d"):format(res.code)
  end
  return res.stdout or ""
end

--- rex block ls --json takes the session from REX_BLOCK only, not REX_SESSION,
--- so name the session when REX_BLOCK or REX_SESSION is set
local function session_args()
  local target = vim.env.REX_BLOCK or vim.env.REX_SESSION
  return target and { "-s", target } or {}
end

--- List the live blocks of the current session
---@return table[]|nil, string|nil
function M.list_blocks(rex)
  local args = { "block", "ls", "--json" }
  vim.list_extend(args, session_args())
  local out, err = run(rex, args)
  if not out then
    return nil, err
  end
  local ok, decoded = pcall(vim.json.decode, out)
  if not ok or type(decoded) ~= "table" then
    return nil, "cannot parse the block list from rex"
  end
  return decoded.blocks or {}
end

---@return true|nil, string|nil
function M.close_block(rex, block_id)
  local _, err = run(rex, { "block", "close", block_id })
  if err then
    return nil, err
  end
  return true
end

--- Open a markdown preview beside the anchor (REX_BLOCK when set, else the focused block)
---@param opts { split: string, ratio: number, focus: boolean, label: string }
---@return true|nil, string|nil
function M.open_preview(rex, path, opts)
  local args = {
    "block",
    "new",
    "--split",
    opts.split,
    "--ratio",
    tostring(opts.ratio),
    "--focus=" .. tostring(opts.focus),
    "--label",
    opts.label,
    M.FLAVOR,
    vim.json.encode({ path = path }),
  }
  local _, err = run(rex, args)
  if err then
    return nil, err
  end
  return true
end

return M
