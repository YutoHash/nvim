-- ~/.config/nvim/init.lua
-- Aucun gestionnaire de plugins. Les plugins sont chargés automatiquement
-- par Neovim depuis ~/.config/nvim/pack/plugins/start/ (voir
-- scripts/sync-plugins-native.sh). Ce fichier ne fait QUE la config.

require("config.options")
require("config.keymaps")
require("plugins")

-- Which-Key : groupes de raccourcis ---------------------------------------
local ok_wk = pcall(require, "which-key")
if ok_wk then
  require("which-key").add({
    { "<leader>b", group = "Buffers" },
    { "<leader>c", group = "Code / LSP" },
    { "<leader>d", group = "Debug" },
    { "<leader>f", group = "File / Find" },
    { "<leader>g", group = "Git" },
    { "<leader>h", group = "Harpoon" },
    { "<leader>l", group = "LSP / Saga" },
    { "<leader>o", group = "Oil / Tree" },
    { "<leader>q", group = "Quit / Session" },
    { "<leader>s", group = "Search" },
    { "<leader>t", group = "Terminal / Test" },
    { "<leader>u", group = "UI / Toggles" },
    { "<leader>w", group = "Windows" },
    { "<leader>x", group = "Diagnostics / Quickfix" },
    { "<leader>y", group = "Yank" },
    { "g", group = "Goto" },
    { "[", group = "Previous" },
    { "]", group = "Next" },
  })
end

-- Coloration syntaxique ----------------------------------------------------
-- Les plugins kotlin-vim, vim-terraform, Dockerfile.vim et ansible-vim
-- complètent Treesitter pour les fichiers du stack cible.
vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

-- Fuzzyfinder : Telescope --------------------------------------------------
local ok_telescope, builtin = pcall(require, "telescope.builtin")
if ok_telescope then
  -- Find / files
  vim.keymap.set("n", "<leader><space>", builtin.find_files, { desc = "Find files" })
  vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
  vim.keymap.set("n", "<leader>fr", builtin.oldfiles, { desc = "Recent files" })
  vim.keymap.set("n", "<leader>fR", builtin.resume, { desc = "Resume last picker" })

  -- Grep / search
  vim.keymap.set("n", "<leader>/", builtin.live_grep, { desc = "Grep (root dir)" })
  vim.keymap.set("n", "<leader>sg", builtin.live_grep, { desc = "Grep (root dir)" })
  vim.keymap.set("n", "<leader>sG", function()
    builtin.live_grep({ default_text = vim.fn.expand("<cword>") })
  end, { desc = "Grep under cursor" })
  vim.keymap.set("n", "<leader>sw", function()
    builtin.grep_string({ word_match = "-w" })
  end, { desc = "Grep word under cursor" })
  vim.keymap.set("v", "<leader>sw", builtin.grep_string, { desc = "Grep selection" })
  vim.keymap.set("n", "<leader>sb", builtin.current_buffer_fuzzy_find, { desc = "Grep buffer" })
  vim.keymap.set("n", "<leader>sB", builtin.buffers, { desc = "Buffers" })

  -- Help / commands / keymaps
  vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "Help" })
  vim.keymap.set("n", "<leader>sk", builtin.keymaps, { desc = "Keymaps" })
  vim.keymap.set("n", "<leader>sc", builtin.commands, { desc = "Commands" })
  vim.keymap.set("n", "<leader>sC", builtin.command_history, { desc = "Command history" })
  vim.keymap.set("n", "<leader>sm", builtin.marks, { desc = "Marks" })
  vim.keymap.set("n", "<leader>sR", builtin.registers, { desc = "Registers" })
  vim.keymap.set("n", "<leader>s:", builtin.search_history, { desc = "Search history" })

  -- LSP pickers
  vim.keymap.set("n", "<leader>ss", builtin.lsp_document_symbols, { desc = "Document symbols" })
  vim.keymap.set("n", "<leader>sS", builtin.lsp_workspace_symbols, { desc = "Workspace symbols" })
  vim.keymap.set("n", "<leader>sd", builtin.diagnostics, { desc = "Diagnostics" })
  vim.keymap.set("n", "<leader>sD", function()
    builtin.diagnostics({ bufnr = 0 })
  end, { desc = "Buffer diagnostics" })

  -- Git
  vim.keymap.set("n", "<leader>gf", builtin.git_files, { desc = "Git files" })
  vim.keymap.set("n", "<leader>gF", builtin.git_files, { desc = "Git files" })
  vim.keymap.set("n", "<leader>gc", builtin.git_commits, { desc = "Git commits" })
  vim.keymap.set("n", "<leader>gC", builtin.git_bcommits, { desc = "Git commits (file)" })
  vim.keymap.set("n", "<leader>gs", builtin.git_status, { desc = "Git status" })
  vim.keymap.set("n", "<leader>gS", builtin.git_stash, { desc = "Git stash" })
  vim.keymap.set("n", "<leader>gB", builtin.git_branches, { desc = "Git branches" })

  -- Buffers
  vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
end

-- Tree ----------------------------------------------------------------------
local ok_tree = pcall(require, "nvim-tree")
if ok_tree then
  -- Ouvre l'explorateur et revele le fichier courant (comme dans LazyVim).
  vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Toggle tree (reveal file)" })
end

-- LSP -----------------------------------------------------------------------
-- Rend ~/.local/bin disponible pour les serveurs LSP installés manuellement.
vim.env.PATH = vim.fn.expand("~/.local/bin") .. ":" .. vim.env.PATH

-- Toute la configuration LSP (y compris kotlin-lsp) est centralisée dans
-- lua/plugins/lsp.lua. Seuls les raccourcis LSP globaux sont définis ici.

local on_attach_keys = function(_, bufnr)
  local function opts(desc)
    return { buffer = bufnr, desc = desc }
  end

  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts("Goto Definition"))
  vim.keymap.set("n", "gr", vim.lsp.buf.references, opts("References"))
  vim.keymap.set("n", "gI", vim.lsp.buf.implementation, opts("Goto Implementation"))
  vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, opts("Goto Type Definition"))
  vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts("Goto Declaration"))
  vim.keymap.set("n", "K", vim.lsp.buf.hover, opts("Hover"))
  vim.keymap.set("n", "gK", vim.lsp.buf.signature_help, opts("Signature Help"))
  vim.keymap.set("i", "<C-s>", vim.lsp.buf.signature_help, opts("Signature Help"))
  vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, opts("Code Action"))
  vim.keymap.set({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, opts("Run Codelens"))
  vim.keymap.set("n", "<leader>cC", vim.lsp.codelens.refresh, opts("Refresh Codelens"))
  vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, opts("Rename"))
  vim.keymap.set("n", "<leader>cI", "<cmd>LspInfo<cr>", opts("Lsp Info"))
end

-- K global robuste : hover LSP si un client est initialise, sinon keywordprg.
-- Cela evite que K tombe sur man quand le mapping buffer-local LSP n'est pas
-- encore en place ou quand le LSP met du temps a demarrer.
vim.keymap.set("n", "K", function()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  local initialized = {}
  for _, c in ipairs(clients) do
    if c.initialized then
      table.insert(initialized, c)
    end
  end
  if #initialized > 0 then
    vim.lsp.buf.hover()
  elseif #clients > 0 then
    vim.notify("LSP en cours d'initialisation...", vim.log.levels.INFO)
  else
    vim.cmd("normal! K")
  end
end, { desc = "Hover / Keywordprg" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args) on_attach_keys(nil, args.buf) end,
})
