local ok, todo = pcall(require, "todo-comments")
if not ok then
  return
end

todo.setup({})

vim.keymap.set("n", "<leader>st", "<cmd>TodoTelescope<cr>", { desc = "TODO comments" })
vim.keymap.set("n", "<leader>sT", "<cmd>TodoTelescope keywords=TODO,FIX,FIXME,HACK<cr>", { desc = "TODO/FIXME comments" })
