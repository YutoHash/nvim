local ok, dapui = pcall(require, "dapui")
local dap_ok, dap = pcall(require, "dap")
if not ok or not dap_ok then
  return
end

dapui.setup({})

dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "DAP UI toggle" })
