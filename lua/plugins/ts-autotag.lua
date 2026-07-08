-- Auto-fermeture et renommage des balises HTML/XML/JSX.

local ok, autotag = pcall(require, "nvim-ts-autotag")
if not ok then
  return
end

autotag.setup({})
