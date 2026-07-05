local ok, luasnip = pcall(require, "luasnip")
if not ok then
  return
end

luasnip.setup({
  history = true,
  delete_check_events = "TextChanged",
})
