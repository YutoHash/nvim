-- ~/.config/nvim/lua/plugins/init.lua
-- Charge les configurations de plugins. Chaque module est protégé par pcall
-- pour que Neovim démarre même si un plugin est absent.

local plugins = {
  "catppuccin",
  "lualine",
  "treesitter",
  "gitsigns",
  "autopairs",
  "ts-comments",
  "luasnip",
  "cmp",
  "conform",
  "trouble",
  "todo-comments",
  "flash",
  "dap",
  "dap-ui",
  "dap-virtual-text",
}

for _, name in ipairs(plugins) do
  local ok, err = pcall(require, "plugins." .. name)
  if not ok then
    vim.notify("Failed to load plugin config '" .. name .. "': " .. tostring(err), vim.log.levels.ERROR)
  end
end
