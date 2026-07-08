local ok, harpoon = pcall(require, "harpoon")
if not ok then
  return
end

harpoon:setup({})

local function map(key, fn, desc)
  vim.keymap.set("n", key, fn, { desc = desc })
end

map("<leader>a", function()
  harpoon:list():add()
end, "Harpoon add file")

map("<leader>A", function()
  harpoon.ui:toggle_quick_menu(harpoon:list())
end, "Harpoon menu")

map("<leader>1", function()
  harpoon:list():select(1)
end, "Harpoon file 1")
map("<leader>2", function()
  harpoon:list():select(2)
end, "Harpoon file 2")
map("<leader>3", function()
  harpoon:list():select(3)
end, "Harpoon file 3")
map("<leader>4", function()
  harpoon:list():select(4)
end, "Harpoon file 4")

map("<leader>hj", function()
  harpoon:list():prev()
end, "Harpoon previous")
map("<leader>hk", function()
  harpoon:list():next()
end, "Harpoon next")
