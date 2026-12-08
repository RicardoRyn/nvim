if vim.g.vscode then
  return
end

-- TODO: 使用safely函数包裹后配置失效，这种懒加载方式不行吗？
require("tiny-cmdline").setup({
  position = {
    x = "50%", -- horizontal: "0%" = left, "50%" = center, "100%" = right
    y = "30%", -- vertical:   "0%" = top,  "50%" = center, "100%" = bottom
  },
  -- Cmdline types rendered at the bottom of the screen instead of centered
  -- "/" and "?" (search) are kept native by default
  native_types = {},
})
