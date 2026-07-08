-- Configuration de la barre de statut (lualine).
--
-- lualine fournit deux zones principales :
--   * sections  : barre en bas de l'ecran (mode, fichier, diagnostics, etc.)
--   * tabline   : barre en haut de l'ecran (liste des buffers + onglets)
--
-- Composants utilises :
--   * mode       : mode actuel (NORMAL, INSERT, VISUAL...)
--   * branch     : branche Git courante
--   * diff       : statistiques Git (+/-)
--   * diagnostics : resume des diagnostics du buffer (E/W/H/I)
--   * filename   : nom du fichier (path = 1 affiche le chemin relatif)
--   * encoding   : encodage du fichier
--   * fileformat : format de fin de ligne (unix/dos/mac)
--   * filetype   : type du fichier
--   * lsp_clients : liste des serveurs LSP attaches (fonction personnalisee)
--   * progress   : position verticale dans le fichier (%)
--   * location   : ligne:colonne du curseur

local ok, lualine = pcall(require, "lualine")
if not ok then
  return
end

-- Fonction personnalisee affichant les serveurs LSP attaches au buffer.
-- Retourne une chaine vide si aucun LSP n'est actif, par exemple dans un
-- fichier texte ou markdown. Cela permet de voir immediatement quel serveur
-- travaille (ex: "LSP: kotlin-lsp" ou "LSP: lua_ls, jdtls").
local function lsp_clients()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ""
  end
  local names = {}
  for _, c in ipairs(clients) do
    table.insert(names, c.name)
  end
  return "LSP: " .. table.concat(names, ", ")
end

lualine.setup({
  options = {
    -- "auto" detecte le colorscheme actuel. Avant on utilisait "catppuccin",
    -- mais le theme lualine de catppuccin n'est pas fourni par toutes les
    -- versions du plugin, ce qui generait un warning au demarrage.
    theme = "auto",
    -- Une seule statusline partagee par toutes les fenetres.
    globalstatus = true,
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "encoding", "fileformat", "filetype", lsp_clients },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
  tabline = {
    -- Liste des buffers ouverts en haut a gauche.
    lualine_a = { "buffers" },
    -- Numeros des onglets (tabpages) en haut a droite.
    lualine_z = { "tabs" },
  },
})
