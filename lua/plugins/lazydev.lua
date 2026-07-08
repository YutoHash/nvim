-- Configuration optimisee du LSP Lua (lua_ls) pour le developpement Neovim.
-- Remplace la configuration manuelle de lua_ls dans lua/plugins/lsp.lua.

local ok, lazydev = pcall(require, "lazydev")
if not ok then
  return
end

lazydev.setup({
  library = {
    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    { path = "lazy.nvim", words = { "LazyVim" } },
    { path = "snacks.nvim", words = { "Snacks" } },
  },
})

-- Integre lazydev avec vim.lsp.config (Neovim 0.11+).
local ok_lsp, lspconfig_integration = pcall(require, "lazydev.integrations.lspconfig")
if ok_lsp then
  lspconfig_integration.setup()
end
