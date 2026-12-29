require("mini.misc").safely("later", function()
  local MiniAi = require("mini.ai")
  local MiniExtra = require("mini.extra")

  MiniAi.setup({
    mappings = {
      around_next = "aN",
      inside_next = "iN",
      around_last = "aP",
      inside_last = "iP",
    },
    custom_textobjects = {
      ["0"] = MiniExtra.gen_ai_spec.number(),
      B = MiniExtra.gen_ai_spec.buffer(),
      D = MiniExtra.gen_ai_spec.diagnostic(),
      F = MiniAi.gen_spec.function_call(),
      I = MiniExtra.gen_ai_spec.indent(),
      L = MiniExtra.gen_ai_spec.line(),
    },
  })
end)
