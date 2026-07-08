-- UI amelioree pour vim.ui.select et vim.ui.input.
-- Remplace les prompts basiques de Neovim par Telescope / une UI native.

local ok, dressing = pcall(require, "dressing")
if not ok then
  return
end

dressing.setup({
  input = {
    enabled = true,
    default_prompt = "Input:",
    trim_prompt = true,
    border = "rounded",
    relative = "cursor",
  },
  select = {
    enabled = true,
    backend = { "telescope", "fzf_lua", "fzf", "builtin", "nui" },
    telescope = require("telescope.themes").get_dropdown({}),
    builtin = {
      border = "rounded",
    },
  },
})
