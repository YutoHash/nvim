-- Configuration visuelle des diagnostics LSP (erreurs, warnings, hints, infos).
--
-- Les diagnostics sont publies par les serveurs LSP. Ce fichier definit :
--   * les icones dans la gouttiere (signcolumn)
--   * le texte virtuel a cote du code
--   * le soulignement des problemes
--   * l'apparence de la fenetre flottante (<leader>cd)
--
-- Les icones sont encodees en UTF-8 avec des echappements \x.. pour eviter
-- les problemes d'encodage. Ce sont des caracteres Unicode standards ; ils
-- s'affichent sans Nerd Font. Pour utiliser des icones Nerd Font, remplace
-- les chaines par les codes UTF-8 correspondants.

-- Icones affichees dans la colonne de signes (gauche des numeros de ligne).
-- Error / Warn / Hint / Info sont les 4 niveaux de severite de vim.diagnostic.
local signs = {
  Error = "\xe2\x9c\x97", -- croix rouge
  Warn  = "\xe2\x9a\xa0", -- triangle d'avertissement
  Hint  = "\xe2\x9e\xa4", -- fleche (indice)
  Info  = "\xe2\x84\xb9", -- i d'information
}

for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  -- text     : caractere affiche dans la gouttiere
  -- texthl   : groupe de mise en forme du texte
  -- numhl    : groupe de mise en forme du numero de ligne
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
end

vim.diagnostic.config({
  -- Affiche le diagnostic en fin de ligne, precede d'un petit point noir.
  virtual_text = {
    prefix = "\xe2\x97\x8f", -- petit rond plein
    spacing = 2,
    source = "if_many",      -- affiche "[source]" s'il y a plusieurs sources
  },

  -- Active les signes dans la gouttiere (icones definies ci-dessus).
  signs = true,

  -- Souligne le texte concerne par le diagnostic.
  underline = true,

  -- Ne recalcule pas les diagnostics pendant la saisie en mode insertion
  -- (moins de bruit visuel, recalcul a la sortie du mode insertion).
  update_in_insert = false,

  -- Trie les diagnostics par severite : erreurs avant warnings avant infos.
  severity_sort = true,

  -- Apparence de la fenetre flottante ouverte par <leader>cd.
  float = {
    border = "rounded", -- bord arrondi
    source = true,      -- affiche la source du diagnostic (ex: "Kotlin")
    header = "",        -- pas de titre "Diagnostics:"
    prefix = "",        -- pas de prefixe sur chaque ligne
  },
})
