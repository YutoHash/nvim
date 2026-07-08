-- Affiche le contexte courant (fonction, classe, methode...) en haut du buffer.
--
-- Utile dans les fichiers longs pour toujours voir dans quelle fonction/classe
-- on se trouve, meme apres avoir scrolle.

local ok, context = pcall(require, "treesitter-context")
if not ok then
  return
end

context.setup({
  enable = true,
  max_lines = 5,
  min_window_height = 10,
  line_numbers = true,
  multiline_threshold = 20,
  trim_scope = "outer",
  mode = "cursor",
  separator = "─",
  zindex = 20,
})
