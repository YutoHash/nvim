-- Linting externe en complement du LSP et de conform.nvim.
--
-- nvim-lint lance des linters externes (ktlint, eslint, shellcheck, etc.) et
-- affiche les diagnostics dans Neovim.

local ok, lint = pcall(require, "lint")
if not ok then
  return
end

lint.linters_by_ft = {
  kotlin = { "ktlint" },
  java = {},
  typescript = { "eslint_d" },
  javascript = { "eslint_d" },
  sh = { "shellcheck" },
  bash = { "shellcheck" },
  yaml = { "yamllint" },
  markdown = { "markdownlint" },
}

-- Lancer le lint a la sauvegarde et a l'entree dans un buffer.
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
  callback = function()
    lint.try_lint()
  end,
})

vim.keymap.set("n", "<leader>cl", function()
  lint.try_lint()
end, { desc = "Run linter" })
