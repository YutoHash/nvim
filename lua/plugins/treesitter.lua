local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  return
end

ts.setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

local parsers = {
  "bash",
  "css",
  "html",
  "java",
  "javascript",
  "json",
  "kotlin",
  "lua",
  "markdown",
  "query",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

-- Install target parsers if they are not already present.
pcall(function()
  ts.install(parsers)
end)

-- Map parser names to Neovim filetypes for highlight/indent autocommands.
local filetype_map = {
  bash = "bash",
  css = "css",
  html = "html",
  java = "java",
  javascript = "javascript",
  json = "json",
  kotlin = "kotlin",
  lua = "lua",
  markdown = "markdown",
  query = "query",
  tsx = "tsx",
  typescript = "typescript",
  vim = "vim",
  vimdoc = "help",
  yaml = "yaml",
}

local filetypes = {}
for _, lang in ipairs(parsers) do
  local ft = filetype_map[lang]
  if ft then
    table.insert(filetypes, ft)
  end
end

-- Enable Treesitter highlighting and indentation for the target filetypes.
vim.api.nvim_create_autocmd("FileType", {
  pattern = filetypes,
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    pcall(function()
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end)
  end,
})
