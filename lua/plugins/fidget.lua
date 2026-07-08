-- fidget.nvim : notifications visuelles de progression LSP.
--
-- Quand un serveur LSP demarre ou effectue une tache longue (import Gradle,
-- indexation, analyse de workspace), il envoie des messages $/progress.
-- fidget affiche ces messages en bas a droite de l'ecran, par exemple :
--   "kotlin-lsp  Indexing project..."
--   "kotlin-lsp  Build: configure build..."
--
-- C'est particulierement utile pour kotlin-lsp (JetBrains) qui peut mettre
-- plusieurs dizaines de secondes a importer un projet multi-module.
-- Sans fidget, on a l'impression que "rien ne se passe".

local ok, fidget = pcall(require, "fidget")
if not ok then
  return
end

fidget.setup({
  progress = {
    display = {
      -- Icone affichee quand une tache est terminee.
      done_icon = "\xe2\x9c\x93", -- coche
      -- Animation pendant le traitement (points qui tournent).
      progress_icon = { pattern = "dots", period = 1 },
      -- Ne pas afficher la duree totale a la fin (moins de bruit).
      completed_duration = false,
    },
  },
  notification = {
    window = {
      -- Fenetre opaque (pas de transparence).
      winblend = 0,
      -- Bord arrondi pour matcher le reste de l'UI.
      border = "rounded",
    },
  },
})
