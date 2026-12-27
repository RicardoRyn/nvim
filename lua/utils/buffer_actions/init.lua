local order = require("utils.buffer_actions.order")
local state = require("utils.buffer_actions.state")
local close = require("utils.buffer_actions.close")
local pin = require("utils.buffer_actions.pin")

local M = {}

function M.is_picking()
  return state.is_picking
end

function M.get_pick_label(bufnr)
  return state.pick_labels[bufnr]
end

M.get_buffer_order = order.get_buffer_order
M.cycle = order.cycle
M.move = order.move
M.is_shared = order.is_shared

M.close = close.close
M.close_current = close.close_current
M.close_all = close.close_all
M.close_others = close.close_others
M.pick_close = close.pick_close
M.close_in_direction = close.close_in_direction

M.toggle_pin = pin.toggle_pin
M.is_pinned = pin.is_pinned

local function track_buffer(args)
  local tab = vim.api.nvim_get_current_tabpage()
  local bufnr = args.buf
  vim.schedule(function()
    if vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buftype == "" then
      order.add_buffer_to_tab(tab, bufnr)
    end
  end)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("SetupBufferActions", { clear = true })

  -- Ignore temporary buffers and tabs while SessionLoadPost restores the lists.
  local function on(events, callback)
    vim.api.nvim_create_autocmd(events, {
      group = group,
      callback = function(args)
        if not vim.g.SessionLoad then
          callback(args)
        end
      end,
    })
  end

  -- BufAdd covers bulk opens; BufEnter also catches buffers shared across tabs.
  on({ "BufAdd", "BufEnter" }, track_buffer)
  on("BufDelete", function(args)
    order.remove_buffer(args.buf)
  end)
  on("TabEnter", order.on_tab_enter)
  on("TabNewEntered", order.on_tab_new_entered)
  on("TabClosedPre", order.on_tab_closed)

  vim.api.nvim_create_autocmd("SessionWritePre", { group = group, callback = order.save_buffer_order })
  vim.api.nvim_create_autocmd("SessionLoadPost", { group = group, callback = order.restore })

  -- With `nvim -p` all tabs initially show the first file until startup finishes.
  if vim.v.vim_did_enter == 1 then
    order.init()
  else
    vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = order.init })
  end
end

return M
