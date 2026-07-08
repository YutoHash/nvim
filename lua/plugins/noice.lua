-- UI moderne pour cmdline, messages et popupmenu.
--
-- noice remplace la ligne de commande en bas de l'ecran par une fenetre
-- flottante, et affiche les messages (erreurs, warnings, recherche...) de
-- maniere elegante. Il utilise nui.nvim comme bibliotheque UI et nvim-notify
-- pour les notifications.

local ok, noice = pcall(require, "noice")
if not ok then
  return
end

noice.setup({
  lsp = {
    -- override markdown rendering so that **cmp** and other plugins use **Treesitter**
    override = {
      ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
      ["vim.lsp.util.stylize_markdown"] = true,
      ["cmp.entry.get_documentation"] = true,
    },
  },
  presets = {
    -- Utilise une cmdline flottante au centre
    command_palette = true,
    -- Affiche les messages de recherche (/, ?) en flottant
    inc_rename = false,
    -- Active le support des longs messages
    long_message_to_split = true,
    -- Utilise lsp_doc_border pour les fenetres LSP
    lsp_doc_border = true,
  },
  -- Routes par defaut : messages d'erreur/warning en notify
  routes = {
    {
      filter = { event = "msg_show", kind = "search_count" },
      opts = { skip = true },
    },
  },
})
