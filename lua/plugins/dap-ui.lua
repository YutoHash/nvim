-- Configuration de l'interface de debug (nvim-dap-ui).
--
-- Le layout est inspire d'IntelliJ IDEA avec :
--   * un panneau gauche pour les variables, watches et la pile d'appel
--   * un panneau droit pour les points d'arret
--   * un panneau bas pour le REPL et la console

local ok, dapui = pcall(require, "dapui")
local dap_ok, dap = pcall(require, "dap")
if not ok or not dap_ok then
  return
end

dapui.setup({
  icons = {
    expanded = "▾",
    collapsed = "▸",
    current_frame = "▸",
  },
  mappings = {
    expand = { "<CR>", "<2-LeftMouse>" },
    open = "o",
    remove = "d",
    edit = "e",
    repl = "r",
    toggle = "t",
  },
  controls = {
    enabled = true,
    element = "repl",
    icons = {
      pause = "⏸",
      play = "▶",
      step_into = "⏎",
      step_over = "⏭",
      step_out = "⏮",
      step_back = "b",
      run_last = "▶▶",
      terminate = "⏹",
      disconnect = "⏏",
    },
  },
  floating = {
    border = "rounded",
    mappings = {
      close = { "q", "<Esc>" },
    },
  },
  layouts = {
    {
      elements = {
        { id = "scopes", size = 0.50 },
        { id = "watches", size = 0.25 },
        { id = "stacks", size = 0.25 },
      },
      size = 0.30,
      position = "left",
    },
    {
      elements = {
        { id = "breakpoints", size = 1.0 },
      },
      size = 0.20,
      position = "right",
    },
    {
      elements = {
        { id = "repl", size = 0.60 },
        { id = "console", size = 0.40 },
      },
      size = 0.25,
      position = "bottom",
    },
  },
})

-- Ouvre / ferme l'interface automatiquement au demarrage / arret d'une session.
dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

-- Raccourcis manuels pour controler l'interface.
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "DAP UI toggle" })
vim.keymap.set("n", "<leader>dU", function()
  dapui.open({ reset = true })
end, { desc = "DAP UI reset layout" })
