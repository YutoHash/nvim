-- ~/.config/nvim/init.lua
-- Aucun gestionnaire de plugins. Les plugins sont chargés automatiquement
-- par Neovim depuis ~/.config/nvim/pack/plugins/start/ (voir
-- scripts/sync-plugins-native.sh). Ce fichier ne fait QUE la config.

require("config.options")
require("config.keymaps")
require("plugins")

-- Which-Key : affiche les raccourcis après une touche de leader ------------
local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
  wk.setup({
    preset = "modern",
    delay = 500,
    plugins = {
      marks = true,
      registers = true,
      spelling = { enabled = false },
    },
    win = {
      border = "rounded",
      padding = { 1, 2 },
    },
  })

  wk.add({
    { "<leader>b", group = "Buffers" },
    { "<leader>c", group = "Code / LSP" },
    { "<leader>f", group = "Find / Files" },
    { "<leader>g", group = "Git" },
    { "<leader>s", group = "Search" },
    { "<leader>u", group = "UI / Toggles" },
    { "<leader>x", group = "Diagnostics / Quickfix" },
    { "g", group = "Goto" },
    { "[", group = "Précédent" },
    { "]", group = "Suivant" },
  })
end

-- Coloration syntaxique -----------------------------------------------
-- Java, TypeScript/HTML/CSS (Angular), YAML, Dockerfile sont déjà gérés
-- nativement par Neovim (syntax on suffit). kotlin-vim comble le seul trou.
vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

-- Fuzzyfinder : Telescope -----------------------------------------------
local ok_telescope, telescope = pcall(require, "telescope")
if ok_telescope then
  telescope.setup({
    defaults = {
      prompt_prefix = "   ",
      selection_caret = "❯ ",
      path_display = { "truncate" },
      dynamic_preview_title = true,
      sorting_strategy = "ascending",
      layout_config = {
        horizontal = { prompt_position = "top", preview_width = 0.55 },
      },
    },
    pickers = {
      find_files = {
        hidden = true,
        find_command = vim.fn.executable("fd") == 1
            and { "fd", "--type", "f", "--hidden", "--strip-cwd-prefix", "--exclude", ".git" }
          or nil,
      },
      live_grep = {
        additional_args = function()
          return { "--hidden", "--glob", "!.git/**" }
        end,
      },
    },
  })

  local builtin = require("telescope.builtin")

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
  vim.keymap.set("n", "<leader>gc", builtin.git_commits, { desc = "Git commits" })
  vim.keymap.set("n", "<leader>gC", builtin.git_bcommits, { desc = "Git commits (file)" })
  vim.keymap.set("n", "<leader>gs", builtin.git_status, { desc = "Git status" })
  vim.keymap.set("n", "<leader>gS", builtin.git_stash, { desc = "Git stash" })
  vim.keymap.set("n", "<leader>gb", builtin.git_branches, { desc = "Git branches" })

  -- Buffers
  vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
end

-- Tree ------------------------------------------------------------------
local ok_tree, nvimtree = pcall(require, "nvim-tree")
if ok_tree then
  local api = require("nvim-tree.api")

  local function tree_on_attach(bufnr)
    local function opts(desc)
      return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
    end

    api.config.mappings.default_on_attach(bufnr)

    vim.keymap.set("n", "l", api.node.open.edit, opts("Open"))
    vim.keymap.set("n", "h", api.node.navigate.parent_close, opts("Close Directory"))
  end

  nvimtree.setup({ on_attach = tree_on_attach })
  vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle tree" })
end

-- LSP ---------------------------------------------------------------------
-- Rend ~/.local/bin disponible pour les serveurs LSP installés manuellement.
vim.env.PATH = vim.fn.expand("~/.local/bin") .. ":" .. vim.env.PATH

-- nvim-lspconfig fournit les configs serveur dans lsp/ ; le client LSP
-- natif (vim.lsp) les active avec vim.lsp.enable() (Nvim 0.11+).
local lsp_capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if ok_cmp then
  lsp_capabilities = cmp_nvim_lsp.default_capabilities(lsp_capabilities)
end

vim.lsp.config("*", {
  capabilities = lsp_capabilities,
})

vim.lsp.config("kotlin-lsp", {
  cmd = { "kotlin-lsp", "--stdio" },
  filetypes = { "kotlin" },
  root_markers = {
    "settings.gradle",
    "settings.gradle.kts",
    "build.gradle",
    "build.gradle.kts",
    "pom.xml",
    "build.xml",
  },
})

vim.lsp.enable({ "kotlin-lsp", "angularls", "ts_ls", "jdtls" })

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
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts("Rename (compat)"))
  vim.keymap.set("n", "<leader>cA", vim.lsp.buf.code_action, opts("Source Action"))
  vim.keymap.set("n", "<leader>cI", "<cmd>LspInfo<cr>", opts("Lsp Info"))
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args) on_attach_keys(nil, args.buf) end,
})
