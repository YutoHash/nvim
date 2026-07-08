-- Objets textuels et mouvements bases sur Treesitter.
--
-- Permet de selectionner ou se deplacer par fonction, classe, bloc, etc. :
--   * vif / vaf : selectionner a l'interieur / autour d'une fonction
--   * ]f / [f    : aller a la fonction suivante / precedente
--   * ]c / [c    : aller a la classe suivante / precedente

local ok, textobjects = pcall(require, "nvim-treesitter.textobjects")
if not ok then
  return
end

-- La configuration des textobjects se fait via treesitter.setup().
-- On reutilise le module deja charge par lua/plugins/treesitter.lua.
local ts_ok, ts = pcall(require, "nvim-treesitter")
if not ts_ok then
  return
end

-- On etend la config Treesitter existante avec les textobjects.
ts.setup({
  textobjects = {
    select = {
      enable = true,
      lookahead = true,
      keymaps = {
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = "@class.inner",
        ["aa"] = "@parameter.outer",
        ["ia"] = "@parameter.inner",
        ["ai"] = "@conditional.outer",
        ["ii"] = "@conditional.inner",
        ["al"] = "@loop.outer",
        ["il"] = "@loop.inner",
      },
    },
    move = {
      enable = true,
      set_jumps = true,
      goto_next_start = {
        ["]f"] = "@function.outer",
        ["]c"] = "@class.outer",
      },
      goto_next_end = {
        ["]F"] = "@function.outer",
        ["]C"] = "@class.outer",
      },
      goto_previous_start = {
        ["[f"] = "@function.outer",
        ["[c"] = "@class.outer",
      },
      goto_previous_end = {
        ["[F"] = "@function.outer",
        ["[C"] = "@class.outer",
      },
    },
  },
})
