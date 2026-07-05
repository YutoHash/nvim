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
    lualine = true,
    nvimtree = true,
    telescope = true,
    treesitter = true,
    trouble = true,
    which_key = true,
  },
})

vim.cmd.colorscheme("catppuccin")
