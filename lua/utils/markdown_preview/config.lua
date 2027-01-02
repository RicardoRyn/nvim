local M = {}

-- Options for Markdown Preview for Rex
M.defaults = {
  split = "right", -- Direction of the new preview relative to the anchor block: right / left / above / below
  ratio = 50, -- Share of the split the new preview gets, in percent
  focus = false, -- Whether to move focus into the preview after opening it
}

return M
