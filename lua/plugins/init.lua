-- ~/.config/nvim/lua/plugins/init.lua
-- Point d'entree du chargement des configurations de plugins.
--
-- IMPORTANT : ce fichier ne charge PAS les plugins eux-memes. Les plugins sont
-- deja dans ~/.config/nvim/pack/plugins/start/ (geres par
-- scripts/sync-plugins-native.sh). Ce fichier charge uniquement leur CONFIG,
-- c'est-a-dire les fichiers lua/plugins/<nom>.lua qui appellent setup().
--
-- Chaque module est protege par pcall() pour que Neovim demarre meme si un
-- plugin est momentanement absent ou casse.

local plugins = {
  -- -------------------------------------------------------------------------
  -- UI / Theme
  -- -------------------------------------------------------------------------
  "catppuccin",          -- Theme de couleurs Catppuccin + integrations
  "lualine",             -- Barre de statut + indicateurs LSP
  "nvim-tree",           -- Explorateur de fichiers
  "which-key",           -- Affichage des groupes de raccourcis
  "indent-blankline",    -- Lignes d'indentation

  -- -------------------------------------------------------------------------
  -- Syntaxe / parsing
  -- -------------------------------------------------------------------------
  "treesitter",          -- Coloration/indentation/folding semantique

  -- -------------------------------------------------------------------------
  -- Navigation / fichiers
  -- -------------------------------------------------------------------------
  "telescope",           -- Fuzzy finder
  "oil",                 -- Editeur de filesystem
  "harpoon",             -- Marque-pages rapides
  "undotree",            -- Historique d'annulations

  -- -------------------------------------------------------------------------
  -- Completion / snippets
  -- -------------------------------------------------------------------------
  "luasnip",             -- Moteur de snippets
  "friendly-snippets",   -- Snippets predefinis
  "cmp",                 -- Configuration nvim-cmp

  -- -------------------------------------------------------------------------
  -- LSP / diagnostics
  -- -------------------------------------------------------------------------
  "lsp",                 -- Configuration des serveurs LSP
  "diagnostics",         -- Signes, texte virtuel et affichage des diagnostics
  "fidget",              -- Notifications de progression LSP
  "lspsaga",             -- UI enrichie LSP (hover, peek, outline, rename)
  "trouble",             -- Liste centralisee des diagnostics
  "todo-comments",       -- Mise en evidence TODO/FIXME/NOTE

  -- -------------------------------------------------------------------------
  -- Edition
  -- -------------------------------------------------------------------------
  "autopairs",           -- Fermeture auto des parentheses/crochets
  "ts-comments",         -- Commentaires intelligents
  "surround",            -- Manipulation des paires de caracteres
  "flash",               -- Navigation rapide

  -- -------------------------------------------------------------------------
  -- Git
  -- -------------------------------------------------------------------------
  "gitsigns",            -- Signes Git + blame/actions

  -- -------------------------------------------------------------------------
  -- Debug (DAP)
  -- -------------------------------------------------------------------------
  "dap",                 -- Debug Adapter Protocol
  "dap-ui",              -- Interface de debug
  "dap-virtual-text",    -- Valeurs des variables en debug
}

for _, name in ipairs(plugins) do
  local ok, err = pcall(require, "plugins." .. name)
  if not ok then
    vim.notify("Failed to load plugin config '" .. name .. "': " .. tostring(err), vim.log.levels.ERROR)
  end
end
