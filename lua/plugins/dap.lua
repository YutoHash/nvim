local ok, dap = pcall(require, "dap")
if not ok then
  return
end

-- Java adapter via jdtls with the java-debug bundle.
-- Requires jdtls and the java-debug plugin jar to be installed manually.
local java_debug_dir = vim.fn.expand("~/.local/share/nvim/dap-adapters/java-debug")
local java_debug_jars = vim.fn.glob(java_debug_dir .. "/com.microsoft.java.debug.plugin-*.jar", true, true)

if #java_debug_jars > 0 then
  dap.adapters.java = function(callback)
    callback({
      type = "server",
      host = "127.0.0.1",
      port = 0,
      executable = {
        command = "jdtls",
        args = {
          "-configuration", vim.fn.expand("~/.cache/jdtls/config"),
          "-data", vim.fn.expand("~/.cache/jdtls/workspace"),
        },
      },
    })
  end

  dap.configurations.java = {
    {
      type = "java",
      request = "launch",
      name = "Debug Current File",
      mainClass = "${file}",
      projectName = "${workspaceFolder}",
    },
  }
end

-- Kotlin adapter via kotlin-debug-adapter
if vim.fn.executable("kotlin-debug-adapter") == 1 then
  dap.adapters.kotlin = {
    type = "executable",
    command = "kotlin-debug-adapter",
    args = { "--interpreter=vscode" },
  }

  dap.configurations.kotlin = {
    {
      type = "kotlin",
      request = "launch",
      name = "Debug Kotlin",
      projectRoot = "${workspaceFolder}",
      mainClass = "${file}",
    },
  }
end

-- Keymaps
vim.keymap.set("n", "<F5>", dap.continue, { desc = "DAP continue" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "DAP step over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "DAP step into" })
vim.keymap.set("n", "<F12>", dap.step_out, { desc = "DAP step out" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP toggle breakpoint" })
vim.keymap.set("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Condition: "))
end, { desc = "DAP conditional breakpoint" })
vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "DAP REPL" })
vim.keymap.set("n", "<leader>de", function()
  dap.eval(vim.fn.input("Expression: "))
end, { desc = "DAP eval" })
