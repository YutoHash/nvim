local ok, catppuccin = pcall(require, "catppuccin")
if not ok then
  return
end

catppuccin.setup({
  flavour = "mocha",
  transparent_background = false,
  integrations = {
    cmp = true,
    dap = true,
    gitsigns = true,
    harpoon = true,
    indent_blankline = { enabled = true },
    lualine = true,
    nvimtree = true,
    mason = false,
    telescope = { enabled = true },
    treesitter = true,
    trouble = true,
    which_key = true,
  },
})

vim.cmd.colorscheme("catppuccin")
