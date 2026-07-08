local ok, conform = pcall(require, "conform")
if not ok then
  return
end

conform.setup({
  formatters_by_ft = {
    kotlin = { "ktfmt" },
    java = { "google-java-format" },
    typescript = { "prettier" },
    javascript = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    yaml = { "prettier" },
    json = { "prettier" },
    markdown = { "prettier" },
    sh = { "shfmt" },
    lua = { "stylua" },
    terraform = { "terraform_fmt" },
    hcl = { "terraform_fmt" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_fallback = true,
  },
})

vim.keymap.set({ "n", "x" }, "<leader>cF", function()
  conform.format({ async = true, lsp_fallback = true })
end, { desc = "Formater (Conform)" })
