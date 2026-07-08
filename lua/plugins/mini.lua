-- Collection de modules legers et independants.
--
-- On active ici uniquement les modules complementaires aux plugins existants :
--   * mini.ai      : textobjects ameliores (autour de, a l'interieur de...)
--   * mini.bufremove : fermeture propre de buffer sans casser la mise en page
--   * mini.indentscope : souligne visuellement le scope d'indentation courant

local function setup_module(name, opts)
  local ok, mod = pcall(require, "mini." .. name)
  if ok then
    mod.setup(opts or {})
  end
end

setup_module("ai")
setup_module("bufremove")
setup_module("indentscope", {
  symbol = "│",
  options = { try_as_border = true },
})
