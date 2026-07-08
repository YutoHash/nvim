-- Rendu ameliore du Markdown dans Neovim.
--
-- Affiche les titres, listes, code blocks, checkboxes et liens de maniere plus
-- lisible directement dans l'editeur.

local ok, render_markdown = pcall(require, "render-markdown")
if not ok then
  return
end

render_markdown.setup({
  enabled = true,
  max_file_size = 10,
  preset = "default",
  code = {
    enabled = true,
    sign = true,
    style = "full",
  },
  heading = {
    enabled = true,
    sign = true,
    position = "overlay",
  },
  bullet = {
    enabled = true,
  },
  checkbox = {
    enabled = true,
  },
})

vim.keymap.set("n", "<leader>um", function()
  render_markdown.toggle()
end, { desc = "Toggle markdown rendering" })
