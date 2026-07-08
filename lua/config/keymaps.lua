-- Keymaps inspirés de LazyVim, adaptés sans gestionnaire de plugins --------

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- " " en normal mode ne fait plus reculer d'un caractère
map("n", "<Space>", "<Nop>", opts)

-- Meilleur j/k avec retour à la ligne (wrap)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Bas", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Haut", expr = true, silent = true })

-- Navigation entre les splits
map("n", "<C-h>", "<C-w>h", { desc = "Aller à la fenêtre de gauche", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Aller à la fenêtre du bas", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Aller à la fenêtre du haut", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Aller à la fenêtre de droite", remap = true })

-- Redimensionnement des splits
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Réduire la largeur" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Augmenter la largeur" })
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Augmenter la hauteur" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Réduire la hauteur" })

-- Déplacer les lignes
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Déplacer vers le bas" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Déplacer vers le haut" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Déplacer vers le bas" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Déplacer vers le haut" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Déplacer vers le bas" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Déplacer vers le haut" })

-- Gestion des buffers
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Buffer précédent" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Buffer suivant" })
map("n", "[b", "<cmd>bprevious<CR>", { desc = "Buffer précédent" })
map("n", "]b", "<cmd>bnext<CR>", { desc = "Buffer suivant" })
map("n", "<leader>bb", "<cmd>e #<CR>", { desc = "Autre buffer" })
map("n", "<leader>,", "<cmd>e #<CR>", { desc = "Autre buffer" })
map("n", "<leader>`", "<cmd>e #<CR>", { desc = "Autre buffer" })
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Fermer le buffer" })
map("n", "<leader>bD", "<cmd>:bd<CR>", { desc = "Fermer le buffer et la fenêtre" })
map("n", "<leader>bo", function()
  local current = vim.fn.bufnr("%")
  for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if buf.bufnr ~= current then
      vim.cmd("bdelete " .. buf.bufnr)
    end
  end
end, { desc = "Fermer les autres buffers" })
map("n", "<leader>bl", "<cmd>buffers<CR>", { desc = "Lister les buffers" })

-- Annuler le surlignage de recherche avec Échap
map({ "i", "n", "s" }, "<Esc>", function()
  vim.cmd("noh")
  return "<Esc>"
end, { expr = true, desc = "Échap et annuler la recherche" })

-- Redessiner / nettoyer la recherche / mettre à jour le diff
map("n", "<leader>ur", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", { desc = "Redessiner / nettoyer la recherche" })

-- Recherche plus saine
map("n", "n", "'Nn'[v:searchforward].'zv'", { expr = true, desc = "Résultat de recherche suivant" })
map("x", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Résultat de recherche suivant" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Résultat de recherche suivant" })
map("n", "N", "'nN'[v:searchforward].'zv'", { expr = true, desc = "Résultat de recherche précédent" })
map("x", "N", "'nN'[v:searchforward]", { expr = true, desc = "Résultat de recherche précédent" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Résultat de recherche précédent" })

-- Points d'annulation supplémentaires en insertion
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- Sauvegarder le fichier
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Sauvegarder le fichier" })

-- Keywordprg
map("n", "<leader>K", "<cmd>norm! K<cr>", { desc = "Keywordprg" })

-- Meilleur indent en visuel
map("x", "<", "<gv")
map("x", ">", ">gv")

-- Nouveau fichier
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "Nouveau fichier" })

-- Location list / Quickfix
map("n", "<leader>xl", function()
  local ok, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
  if not ok and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Location List" })

map("n", "<leader>xq", function()
  local ok, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
  if not ok and err then
    vim.notify(err, vim.log.levels.ERROR)
  end
end, { desc = "Quickfix List" })

map("n", "[q", vim.cmd.cprev, { desc = "Quickfix précédent" })
map("n", "]q", vim.cmd.cnext, { desc = "Quickfix suivant" })

-- Format
map({ "n", "x" }, "<leader>cf", function()
  vim.lsp.buf.format({ force = true })
end, { desc = "Formater" })

-- Diagnostics
local diagnostic_goto = function(next, severity)
  return function()
    vim.diagnostic.jump({
      count = (next and 1 or -1) * vim.v.count1,
      severity = severity and vim.diagnostic.severity[severity] or nil,
      float = true,
    })
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Diagnostics de la ligne" })
map("n", "]d", diagnostic_goto(true), { desc = "Diagnostic suivant" })
map("n", "[d", diagnostic_goto(false), { desc = "Diagnostic précédent" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Erreur suivante" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Erreur précédente" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Avertissement suivant" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Avertissement précédent" })

-- Lazygit est gere par toggleterm.lua (<leader>gg).
map("n", "<leader>gl", "<cmd>terminal git log --oneline -20<CR>", { desc = "Git log" })

-- Quitter
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quitter tout" })
map("n", "<leader>Q", "<cmd>qa!<cr>", { desc = "Quitter tout sans sauvegarder" })

-- Inspect
map("n", "<leader>ui", vim.show_pos, { desc = "Inspecter la position" })

-- Terminal
map("n", "<leader>tt", "<cmd>terminal<cr>", { desc = "Terminal (cwd)" })
map({ "n", "t" }, "<c-/>", "<cmd>terminal<cr>", { desc = "Terminal" })
map({ "n", "t" }, "<c-_>", "<cmd>terminal<cr>", { desc = "Terminal" })

-- Fenêtres
map("n", "<leader>-", "<C-W>s", { desc = "Split horizontal", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split vertical", remap = true })
map("n", "<leader>wh", "<C-W>h", { desc = "Fenêtre de gauche", remap = true })
map("n", "<leader>wj", "<C-W>j", { desc = "Fenêtre du bas", remap = true })
map("n", "<leader>wk", "<C-W>k", { desc = "Fenêtre du haut", remap = true })
map("n", "<leader>wl", "<C-W>l", { desc = "Fenêtre de droite", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Fermer la fenêtre", remap = true })
map("n", "<leader>ww", "<C-W>w", { desc = "Autre fenêtre", remap = true })
map("n", "<leader>wm", "<cmd>resize<bar>vertical resize<cr>", { desc = "Maximiser la fenêtre" })

-- Onglets
map("n", "<leader><tab>l", "<cmd>tablast<cr>", { desc = "Dernier onglet" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Fermer les autres onglets" })
map("n", "<leader><tab>f", "<cmd>tabfirst<cr>", { desc = "Premier onglet" })
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "Nouvel onglet" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Onglet suivant" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Fermer l'onglet" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Onglet précédent" })

-- Toggles
map("n", "<leader>us", function()
  vim.opt.spell = not vim.opt.spell:get()
end, { desc = "Toggle spell" })
map("n", "<leader>uw", function()
  vim.opt.wrap = not vim.opt.wrap:get()
end, { desc = "Toggle wrap" })
map("n", "<leader>uL", function()
  vim.opt.relativenumber = not vim.opt.relativenumber:get()
end, { desc = "Toggle relative number" })
map("n", "<leader>ul", function()
  vim.opt.number = not vim.opt.number:get()
end, { desc = "Toggle line number" })
map("n", "<leader>ud", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Toggle diagnostics" })
map("n", "<leader>ub", function()
  vim.o.background = vim.o.background == "dark" and "light" or "dark"
end, { desc = "Toggle background" })
map("n", "<leader>uC", function()
  vim.cmd("Telescope colorscheme")
end, { desc = "Colorscheme" })
map("n", "<leader>ua", function()
  local ok, autopairs = pcall(require, "nvim-autopairs")
  if ok then
    autopairs.toggle()
    vim.notify("Autopairs " .. (autopairs.state.disabled and "disabled" or "enabled"), vim.log.levels.INFO)
  end
end, { desc = "Toggle autopairs" })
map("n", "<leader>ut", function()
  if vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] then
    vim.treesitter.stop()
  else
    vim.treesitter.start()
  end
end, { desc = "Toggle treesitter highlight" })
map("n", "<leader>uz", function()
  vim.opt.foldcolumn = vim.opt.foldcolumn:get() == "0" and "1" or "0"
end, { desc = "Toggle foldcolumn" })
map("n", "<leader>un", function()
  local ok, notify = pcall(require, "notify")
  if ok then
    notify.dismiss({ silent = true, pending = true })
  end
end, { desc = "Dismiss notifications" })

-- Navigation rapide dans le fichier
map("n", "H", "^", { desc = "Début de ligne" })
map("n", "L", "$", { desc = "Fin de ligne" })
map("v", "H", "^", { desc = "Début de ligne" })
map("v", "L", "$", { desc = "Fin de ligne" })

-- Garde le curseur au centre pendant le défilement
map("n", "<C-d>", "<C-d>zz", opts)
map("n", "<C-u>", "<C-u>zz", opts)

-- J ne bouge plus le curseur en fin de ligne
map("n", "J", "mzJ`z", opts)

-- Copier / coller dans le presse-papiers système
map({ "n", "v" }, "<leader>y", "\"+y", { desc = "Copier dans le presse-papiers" })
map("n", "<leader>Y", "\"+Y", { desc = "Copier la ligne dans le presse-papiers" })
map({ "n", "v" }, "<leader>yd", "\"_d", { desc = "Supprimer sans registre" })
map("v", "<leader>p", "\"_dP", { desc = "Coller sans écraser le registre" })

-- Annuler / refaire
map("n", "U", "<C-r>", { desc = "Refaire" })

-- Sauvegarder et quitter
map("n", "<leader>fs", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quitter" })

-- Désactiver les touches fléchées pour rester sur hjkl
map({ "n", "i", "v" }, "<Up>", "<Nop>", opts)
map({ "n", "i", "v" }, "<Down>", "<Nop>", opts)
map({ "n", "i", "v" }, "<Left>", "<Nop>", opts)
map({ "n", "i", "v" }, "<Right>", "<Nop>", opts)
