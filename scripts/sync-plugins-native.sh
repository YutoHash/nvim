#!/usr/bin/env bash
set -euo pipefail

# Synchronise les plugins Neovim dans ~/.config/nvim/pack/plugins/start/.
#
# Ce script n'utilise PAS de gestionnaire de plugins (pas de lazy/packer/plug).
# Il clone/met a jour directement les depots Git listes ci-dessous.
# Neovim charge automatiquement tout ce qui se trouve dans pack/plugins/start/.
#
# Usage :
#   bash scripts/sync-plugins-native.sh
#
# Apres un ajout/modification dans PLUGINS, relancer ce script puis redemarrer Neovim.

PLUGINS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim/pack/plugins/start"
mkdir -p "$PLUGINS_DIR"

# PLUGINS -- liste des depots GitHub a installer.
# Format : "proprietaire/nom-du-depot".
# Les commentaires ci-dessous decrivent le role de chaque plugin.
PLUGINS=(
  # ---------------------------------------------------------------------------
  # Bibliotheques partagees / dependances
  # ---------------------------------------------------------------------------
  "nvim-lua/plenary.nvim"            # Bibliotheque Lua utilisee par telescope, gitsigns, etc.
  "nvim-tree/nvim-web-devicons"      # Icônes pour fichiers (telescope, nvim-tree, lualine...)

  # ---------------------------------------------------------------------------
  # UI / Theme
  # ---------------------------------------------------------------------------
  "catppuccin/nvim"                  # Theme de couleurs Catppuccin (Mocha par defaut)
  "nvim-lualine/lualine.nvim"        # Barre de statut en bas + ligne d'onglets en haut
  "nvim-tree/nvim-tree.lua"          # Explorateur de fichiers en arbre (<leader>e)
  "lukas-reineke/indent-blankline.nvim"  # Lignes verticales pour visualiser l'indentation

  # ---------------------------------------------------------------------------
  # Syntaxe / parsing
  # ---------------------------------------------------------------------------
  "nvim-treesitter/nvim-treesitter"  # Parseur incremental : coloration, indentation, folding avance
  "udalov/kotlin-vim"                # Filetype Kotlin (complement a Treesitter)
  "hashivim/vim-terraform"           # Filetype Terraform/HCL
  "ekalinin/Dockerfile.vim"          # Filetype Dockerfile
  "pearofducks/ansible-vim"          # Filetype Ansible/YAML specifique Ansible

  # ---------------------------------------------------------------------------
  # Fuzzy finder
  # ---------------------------------------------------------------------------
  "nvim-telescope/telescope.nvim"        # Fuzzy finder general (<leader>f, <leader>s, <leader>g)
  "nvim-telescope/telescope-fzf-native.nvim"  # Backend fzf natif (plus rapide) pour telescope
  "nvim-telescope/telescope-ui-select.nvim"   # Remplace vim.ui.select par Telescope

  # ---------------------------------------------------------------------------
  # UI / UX supplementaires
  # ---------------------------------------------------------------------------
  "stevearc/dressing.nvim"             # UI pour vim.ui.select / vim.ui.input
  "akinsho/bufferline.nvim"            # Onglets de buffers style LazyVim
  "folke/lazydev.nvim"                 # Configuration Lua LSP optimisee
  "Bilal2453/luvit-meta"               # Metadata luvit pour lazydev
  "windwp/nvim-ts-autotag"             # Auto-fermeture/renommage de balises HTML/XML

  # ---------------------------------------------------------------------------
  # Completion / snippets
  # ---------------------------------------------------------------------------
  "hrsh7th/nvim-cmp"                 # Moteur d'autocompletion
  "hrsh7th/cmp-nvim-lsp"             # Source nvim-cmp pour les completions LSP
  "L3MON4D3/LuaSnip"                 # Moteur de snippets
  "saadparwaiz1/cmp_luasnip"         # Source nvim-cmp pour LuaSnip
  "rafamadriz/friendly-snippets"     # Collection de snippets predefinis

  # ---------------------------------------------------------------------------
  # LSP (Language Server Protocol)
  # ---------------------------------------------------------------------------
  "neovim/nvim-lspconfig"            # Configurations officielles pour de nombreux serveurs LSP
  "mfussenegger/nvim-jdtls"          # Wrapper standard pour jdtls (Java)
  "j-hui/fidget.nvim"                # Notifications visuelles de progression LSP (demarrage, indexation)
  "nvimdev/lspsaga.nvim"             # UI enrichie LSP : hover_doc, peek_definition, outline, rename...

  # ---------------------------------------------------------------------------
  # Diagnostics / quickfix / commentaires
  # ---------------------------------------------------------------------------
  "folke/trouble.nvim"               # Liste centralisee des diagnostics et references (<leader>xx)
  "folke/todo-comments.nvim"         # Mise en evidence des TODO/FIXME/NOTE
  "folke/ts-comments.nvim"           # Commentaires intelligents selon le langage (Treesitter)

  # ---------------------------------------------------------------------------
  # Edition
  # ---------------------------------------------------------------------------
  "windwp/nvim-autopairs"            # Fermeture automatique des parentheses/crochets/guillemets
  "kylechui/nvim-surround"           # Manipulation des paires de caracteres (guillemets, balises...)
  "folke/flash.nvim"                 # Navigation rapide par caracteres/mots (s/S)

  # ---------------------------------------------------------------------------
  # Navigation / fichiers
  # ---------------------------------------------------------------------------
  "stevearc/oil.nvim"                # Editeur de filesystem comme un buffer (<leader>o)
  "ThePrimeagen/harpoon"             # Marque-pages rapides pour fichiers (<leader>h)
  "mbbill/undotree"                  # Visualisation de l'historique d'annulations (<leader>u)

  # ---------------------------------------------------------------------------
  # Git
  # ---------------------------------------------------------------------------
  "lewis6991/gitsigns.nvim"          # Signes de modification Git en gouttiere + blame/actions

  # ---------------------------------------------------------------------------
  # Debug (DAP)
  # ---------------------------------------------------------------------------
  "mfussenegger/nvim-dap"            # Debug Adapter Protocol pour Neovim
  "rcarriga/nvim-dap-ui"             # Interface graphique pour nvim-dap
  "nvim-neotest/nvim-nio"            # Bibliotheque async necessaire a nvim-dap-ui
  "theHamsta/nvim-dap-virtual-text"  # Affichage des valeurs de variables en debug

  # ---------------------------------------------------------------------------
  # UI / UX avancee
  # ---------------------------------------------------------------------------
  "folke/noice.nvim"                 # UI flottante pour cmdline, messages et popupmenu
  "folke/nui.nvim"                   # Bibliotheque UI pour noice et autres plugins
  "rcarriga/nvim-notify"             # Systeme de notifications pour noice
  "echasnovski/mini.nvim"            # Collection de modules legers (ai, bufremove, indentscope...)

  # ---------------------------------------------------------------------------
  # Navigation / edition avancee
  # ---------------------------------------------------------------------------
  "nvim-treesitter/nvim-treesitter-context"     # Affiche le contexte courant en haut du buffer
  "nvim-treesitter/nvim-treesitter-textobjects" # Objets textuels syntaxiques (fonctions, classes...)

  # ---------------------------------------------------------------------------
  # Sessions / projets
  # ---------------------------------------------------------------------------
  "folke/persistence.nvim"           # Sauvegarde/restauration automatique des sessions

  # ---------------------------------------------------------------------------
  # Git avance
  # ---------------------------------------------------------------------------
  "sindrets/diffview.nvim"           # Diff de fichiers, commits et staging area

  # ---------------------------------------------------------------------------
  # Linting
  # ---------------------------------------------------------------------------
  "mfussenegger/nvim-lint"           # Linters externes en complement du LSP

  # ---------------------------------------------------------------------------
  # Terminal
  # ---------------------------------------------------------------------------
  "akinsho/toggleterm.nvim"          # Terminal flottant/dockable

  # ---------------------------------------------------------------------------
  # Markdown
  # ---------------------------------------------------------------------------
  "MeanderingProgrammer/render-markdown.nvim"  # Rendu ameliore du Markdown

  # ---------------------------------------------------------------------------
  # Aide / raccourcis
  # ---------------------------------------------------------------------------
  "folke/which-key.nvim"             # Affiche les groupes de raccourcis apres <leader>
)

for plugin in "${PLUGINS[@]}"; do
  name="${plugin##*/}"
  target="$PLUGINS_DIR/$name"

  # Cas particulier : certains plugins utilisent une branche non principale.
  clone_args=()
  if [[ "$plugin" == "ThePrimeagen/harpoon" ]]; then
    clone_args+=("--branch" "harpoon2")
  fi

  if [[ -d "$target/.git" ]]; then
    echo "Updating $name..."
    git -C "$target" pull --ff-only
  else
    echo "Installing $name..."
    git clone --depth=1 ${clone_args[@]+"${clone_args[@]}"} "https://github.com/$plugin.git" "$target"
  fi
done

# Compilation des extensions natives
FZFNATIVE_DIR="$PLUGINS_DIR/telescope-fzf-native.nvim"
if [[ -d "$FZFNATIVE_DIR" ]]; then
  echo "Building telescope-fzf-native..."
  make -C "$FZFNATIVE_DIR" || echo "Warning: failed to build telescope-fzf-native"
fi

# Mise a jour des parsers Treesitter si nvim est disponible
if command -v nvim >/dev/null 2>&1; then
  nvim --headless -c "TSUpdate" -c "qa" 2>/dev/null || true
fi

echo "Done."
