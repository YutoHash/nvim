#!/usr/bin/env bash
set -euo pipefail

PLUGINS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim/pack/plugins/start"
mkdir -p "$PLUGINS_DIR"

PLUGINS=(
  "nvim-treesitter/nvim-treesitter"
  "lewis6991/gitsigns.nvim"
  "windwp/nvim-autopairs"
  "folke/ts-comments.nvim"
  "nvim-lualine/lualine.nvim"
  "catppuccin/nvim"
  "hrsh7th/nvim-cmp"
  "L3MON4D3/LuaSnip"
  "saadparwaiz1/cmp_luasnip"
  "hrsh7th/cmp-nvim-lsp"
  "stevearc/conform.nvim"
  "folke/trouble.nvim"
  "folke/todo-comments.nvim"
  "folke/flash.nvim"
  "mfussenegger/nvim-dap"
  "rcarriga/nvim-dap-ui"
  "nvim-neotest/nvim-nio"
  "theHamsta/nvim-dap-virtual-text"
)

for plugin in "${PLUGINS[@]}"; do
  name="${plugin##*/}"
  target="$PLUGINS_DIR/$name"
  if [[ -d "$target/.git" ]]; then
    echo "Updating $name..."
    git -C "$target" pull --ff-only
  else
    echo "Installing $name..."
    git clone --depth=1 "https://github.com/$plugin.git" "$target"
  fi
done

# Update Treesitter parsers if nvim is available
if command -v nvim >/dev/null 2>&1; then
  nvim --headless -c "TSUpdate" -c "qa" 2>/dev/null || true
fi

echo "Done."
