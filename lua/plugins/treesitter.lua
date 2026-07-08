local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  return
end

pcall(ts.setup)

local parsers = {
  "bash",
  "css",
  "dockerfile",
  "graphql",
  "hcl",
  "html",
  "java",
  "javascript",
  "json",
  "kotlin",
  "lua",
  "markdown",
  "markdown_inline",
  "query",
  "terraform",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
}

-- Ensure target parsers are installed synchronously so they are available
-- without relying on a background task.
local install_ok, install = pcall(require, "nvim-treesitter.install")
if install_ok then
  pcall(function()
    install.install(parsers):wait()
  end)
end

-- Enable Treesitter highlighting and indentation for every filetype.
-- The nvim-treesitter plugin registers the necessary filetype->parser mappings
-- (e.g. typescriptreact -> tsx, sh -> bash), so a wildcard FileType autocommand
-- is sufficient.
--
-- Make sure the default filetype/indent autocommands are registered before this
-- one, so the Treesitter indentexpr is not overwritten by a filetype indent
-- script. (filetype indent on is already set in init.lua.)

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
