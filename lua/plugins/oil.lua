local ok, oil = pcall(require, "oil")
if not ok then
  return
end

oil.setup({
  default_file_explorer = false,
  view_options = {
    show_hidden = true,
  },
  float = {
    padding = 2,
    max_width = 90,
    max_height = 0,
    border = "rounded",
    win_options = {
      winblend = 0,
    },
  },
})

vim.keymap.set("n", "<leader>o", "<cmd>Oil<cr>", { desc = "Open Oil" })
vim.keymap.set("n", "<leader>O", function()
  oil.open_float()
end, { desc = "Open Oil (float)" })
