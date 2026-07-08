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

-- Raccourcis LSP enrichis (optionnels, en complément des raccourcis natifs).
vim.keymap.set("n", "<leader>lh", "<cmd>Lspsaga hover_doc<cr>", { desc = "Hover (Lspsaga)" })
vim.keymap.set("n", "<leader>lA", "<cmd>Lspsaga code_action<cr>", { desc = "Code Action (Lspsaga)" })
vim.keymap.set("n", "<leader>lr", "<cmd>Lspsaga rename<cr>", { desc = "Rename (Lspsaga)" })
vim.keymap.set("n", "<leader>lp", "<cmd>Lspsaga peek_definition<cr>", { desc = "Peek definition" })
vim.keymap.set("n", "<leader>lo", "<cmd>Lspsaga outline<cr>", { desc = "Outline" })
