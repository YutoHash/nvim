-- Remplace vim.ui.select par Telescope.

local ok, telescope = pcall(require, "telescope")
if not ok then
  return
end

pcall(telescope.load_extension, "ui-select")
