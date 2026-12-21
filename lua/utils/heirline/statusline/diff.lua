local function count(field, prefix, color)
  return {
    provider = function(self)
      local n = self.summary[field] or 0
      return n > 0 and (prefix .. n) or ""
    end,
    hl = { fg = color },
  }
end

return {
  condition = function(self)
    self.summary = vim.b.minidiff_summary
    return self.summary ~= nil and (self.summary.n_ranges or 0) > 0
  end,
  { provider = " (" },
  count("add", "+", "git_add"),
  count("change", "~", "git_change"),
  count("delete", "-", "git_del"),
  count("n_ranges", ":", "statusline_fg"),
  { provider = ")" },
}
