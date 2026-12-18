if vim.g.vscode then
  return
end

local dap = require("dap")
local dap_python = require("dap-python")
local sys = require("utils.system")

local debugpy_path = sys.is_win and vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/Scripts/python.exe"
  or vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"

dap_python.setup(debugpy_path)

if sys.is_win then
  local function get_project_python()
    local cwd = vim.fn.getcwd()
    local venv_python = cwd .. "/.venv/Scripts/python.exe"
    -- Find the project virtual environment's python interpreter
    if vim.fn.filereadable(venv_python) == 1 then
      return venv_python
    else
      return vim.fn.exepath("python") or debugpy_path
    end
  end

  -- Force replacing adapter to solve Windows pop-up
  dap.adapters.python = {
    type = "executable",
    command = debugpy_path,
    args = { "-m", "debugpy.adapter" },
    options = {
      -- Prevent Windows pop-up
      detached = false,
      source_filetype = "python",
    },
  }
  for _, config in ipairs(dap.configurations.python or {}) do
    config.console = "integratedTerminal"
    -- Force using the project environment (only effective for launch mode)
    if config.request == "launch" then
      config.pythonPath = get_project_python
    end
  end
end
