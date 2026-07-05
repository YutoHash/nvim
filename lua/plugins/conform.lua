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
    sh = { "shfmt" },
    lua = { "stylua" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_fallback = true,
  },
})
