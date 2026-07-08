-- Sauvegarde et restauration automatique des sessions par projet.
--
-- persistence enregistre la session (buffers ouverts, splits, etc.) quand on
-- quitte Neovim, et permet de la restaurer rapidement avec un raccourci.

local ok, persistence = pcall(require, "persistence")
if not ok then
  return
end

persistence.setup({
  dir = vim.fn.expand(vim.fn.stdpath("state") .. "/sessions/"),
  options = { "buffers", "curdir", "tabpages", "winsize" },
  pre_save = nil,
  save_empty = false,
})

-- Raccourcis
vim.keymap.set("n", "<leader>qs", function()
  persistence.load()
end, { desc = "Restore session" })

vim.keymap.set("n", "<leader>ql", function()
  persistence.load({ last = true })
end, { desc = "Restore last session" })

vim.keymap.set("n", "<leader>qd", function()
  persistence.stop()
end, { desc = "Don't save current session" })
