vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.termguicolors = true
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 50
vim.g.mapleader = " "

-- Barre de buffers en haut affichant le nom de chaque fichier ------------
vim.opt.showtabline = 2

function _G.bufferline()
  local s = ""
  local current = vim.fn.bufnr("%")
  for i = 1, vim.fn.bufnr("$") do
    if vim.fn.buflisted(i) == 1 then
      local name = vim.fn.bufname(i) ~= "" and vim.fn.fnamemodify(vim.fn.bufname(i), ":t") or "[No Name]"
      local modified = vim.fn.getbufvar(i, "&mod") == 1 and " ●" or ""
      local hl = i == current and "%#TabLineSel#" or "%#TabLine#"
      s = s .. hl .. " " .. i .. ":" .. name .. modified .. " "
    end
  end
  return s
end

vim.opt.tabline = "%!v:lua.bufferline()"
