local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  return
end

pcall(ts.setup)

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

-- Keep target parsers up-to-date without blocking startup.
pcall(ts.update, parsers)

-- Enable Treesitter highlighting and indentation for every filetype.
-- The nvim-treesitter plugin registers the necessary filetype->parser mappings
-- (e.g. typescriptreact -> tsx, sh -> bash), so a wildcard FileType autocommand
-- is sufficient.
--
-- Make sure the default filetype/indent autocommands are registered before this
-- one, so the Treesitter indentexpr is not overwritten by a filetype indent
-- script.
vim.cmd("filetype indent on")

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function(args)
    local started = pcall(vim.treesitter.start, args.buf)
    if started then
      pcall(function()
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end)
    end
  end,
})
