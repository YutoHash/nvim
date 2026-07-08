local ok, saga = pcall(require, "lspsaga")
if not ok then
  return
end

saga.setup({
  ui = {
    border = "rounded",
  },
  symbol_in_winbar = {
    enable = true,
  },
  lightbulb = {
    enable = false,
  },
})

-- Raccourcis LSP enrichis uniques a Lspsaga (les actions standard code_action
-- et rename sont deja sous <leader>ca et <leader>cr dans init.lua).
vim.keymap.set("n", "<leader>lh", "<cmd>Lspsaga hover_doc<cr>", { desc = "Hover (Lspsaga)" })
vim.keymap.set("n", "<leader>lp", "<cmd>Lspsaga peek_definition<cr>", { desc = "Peek definition" })
vim.keymap.set("n", "<leader>lo", "<cmd>Lspsaga outline<cr>", { desc = "Outline" })
