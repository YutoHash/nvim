-- Configuration du debug (DAP - Debug Adapter Protocol).
--
-- Cette config permet de debugger du Java et du Kotlin, comme dans IntelliJ :
--   * poser des points d'arret (<F9>)
--   * lancer le debug (<F5>)
--   * step over / into / out (<F10> / <F11> / <F12>)
--   * inspecter variables, pile d'appel, expressions
--   * attacher a un processus JVM distant (JDWP)
--
-- Plugins associes :
--   * nvim-dap          : moteur DAP
--   * nvim-dap-ui       : interface de debug (voir lua/plugins/dap-ui.lua)
--   * nvim-dap-virtual-text : valeurs des variables affichees dans le code

local ok, dap = pcall(require, "dap")
if not ok then
  return
end

-- ---------------------------------------------------------------------------
-- Java adapter
-- ---------------------------------------------------------------------------
-- Le debug Java fonctionne avec jdtls + le plugin java-debug de Microsoft.
-- Prerequis :
--   * jdtls installe et dans le PATH (ex: brew install jdtls)
--   * le jar java-debug dans ~/.local/share/nvim/dap-adapters/java-debug/
--
-- Ici on configure principalement l'attachement a un processus JDWP, car
-- lancer jdtls avec le bundle java-debug de maniere fiable demande un script
-- specifique. Voir docs/nvim-debug-guide.md pour le lancement direct.

local java_debug_dir = vim.fn.expand("~/.local/share/nvim/dap-adapters/java-debug")
local java_debug_jars = vim.fn.glob(java_debug_dir .. "/com.microsoft.java.debug.plugin-*.jar", true, true)

if #java_debug_jars > 0 then
  -- Cet adapter suppose que jdtls est demarre separement avec le bundle
  -- java-debug. Pour un usage simple, prefere la configuration "Attach JDWP"
  -- ci-dessous.
  dap.adapters.java = {
    type = "server",
    host = "127.0.0.1",
    port = 5005,
  }

  dap.configurations.java = {
    {
      type = "java",
      request = "attach",
      name = "Attach JDWP (port 5005)",
      hostName = "127.0.0.1",
      port = 5005,
    },
    {
      type = "java",
      request = "launch",
      name = "Launch Current File (jdtls + java-debug)",
      mainClass = "${file}",
      projectName = "${workspaceFolder}",
    },
  }
end

-- ---------------------------------------------------------------------------
-- Kotlin adapter (kotlin-debug-adapter par fwcd)
-- ---------------------------------------------------------------------------
-- Prerequis :
--   * kotlin-debug-adapter dans ~/.local/bin (wrapper vers
--     ~/.local/share/nvim/dap-adapters/kotlin-debug-adapter/bin/kotlin-debug-adapter)
--
-- Pour un projet Gradle, kotlin-debug-adapter compile et lance la classe
-- principale automatiquement.

if vim.fn.executable("kotlin-debug-adapter") == 1 then
  dap.adapters.kotlin = {
    type = "executable",
    command = "kotlin-debug-adapter",
    args = { "--interpreter=vscode" },
  }

  -- Retourne une racine de projet valide pour Kotlin : celle detectee par
  -- le module LSP si disponible, sinon le repertoire de travail courant.
  local function kotlin_project_root()
    local name = vim.api.nvim_buf_get_name(0)
    local root
    if _G.lsp_cached_root and name ~= "" then
      root = _G.lsp_cached_root(name)
    end
    if not root or root == "" then
      root = vim.fn.getcwd()
    end
    return root
  end

  dap.configurations.kotlin = {
    {
      type = "kotlin",
      request = "launch",
      name = "Debug Kotlin (current file)",
      projectRoot = kotlin_project_root,
      mainClass = "${file}",
    },
    {
      type = "kotlin",
      request = "attach",
      name = "Attach Kotlin JDWP (port 5005)",
      projectRoot = kotlin_project_root,
      hostName = "127.0.0.1",
      port = 5005,
      timeout = 30000,
    },
  }
end

-- ---------------------------------------------------------------------------
-- Generic JVM attach (utile si le serveur DAP du langage n'est pas configure)
-- ---------------------------------------------------------------------------
if not dap.adapters.jvm then
  dap.adapters.jvm = {
    type = "server",
    host = "127.0.0.1",
    port = 5005,
  }
end

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- Attend qu'un port TCP local soit ouvert, puis appelle callback(true/false).
-- Utilise `nc -z` (disponible sur macOS et Linux) de maniere non bloquante.
local function wait_for_port(port, callback, timeout_ms)
  local remaining = timeout_ms or 10000
  local uv = vim.uv or vim.loop
  local timer = uv.new_timer()

  timer:start(0, 200, vim.schedule_wrap(function()
    vim.fn.system("nc -z 127.0.0.1 " .. port)
    if vim.v.shell_error == 0 then
      timer:stop()
      timer:close()
      callback(true)
    elseif remaining <= 0 then
      timer:stop()
      timer:close()
      callback(false)
    else
      remaining = remaining - 200
    end
  end))
end

-- Retourne le PID ecoutant sur le port TCP local, ou nil si le port est libre.
-- Utilise `lsof -t` (disponible sur macOS et Linux).
local function find_pid_on_port(port)
  local output = vim.fn.system("lsof -t -i :" .. port)
  if vim.v.shell_error ~= 0 then
    return nil
  end
  local pid = tonumber(vim.trim(output))
  return pid
end

-- Demande a l'utilisateur que faire si le port JDWP est deja occupe.
-- Appelle callback(port) avec le port final (eventuellement modifie).
local function ensure_port_available(port, callback)
  local pid = find_pid_on_port(port)
  if not pid then
    callback(port)
    return
  end

  vim.notify(
    "Le port " .. port .. " est deja utilise (PID " .. pid .. ")",
    vim.log.levels.WARN
  )

  vim.ui.select({
    "Tuer le processus existant",
    "Choisir un autre port",
    "Annuler",
  }, {
    prompt = "Port " .. port .. " occupe :",
  }, function(choice)
    if choice == "Tuer le processus existant" then
      vim.fn.system("kill " .. pid)
      -- Attendre que le processus libere le port (max 1s).
      vim.wait(1000, function()
        return find_pid_on_port(port) == nil
      end, 100)
      if find_pid_on_port(port) then
        vim.notify("Impossible de liberer le port " .. port, vim.log.levels.ERROR)
        return
      end
      callback(port)
    elseif choice == "Choisir un autre port" then
      local new_port = tonumber(vim.fn.input("Nouveau port JDWP: ", tostring(port + 1))) or (port + 1)
      ensure_port_available(new_port, callback)
    else
      vim.notify("Lancement annule", vim.log.levels.WARN)
    end
  end)
end

-- Lance un jar (ou une classe principale) avec l'agent JDWP en ecoute, puis
-- s'y attache automatiquement. C'est l'equivalent de "Run > Debug" dans
-- IntelliJ quand on demarre l'application en mode ecoute.
local function start_jvm_listener_and_attach()
  -- 1. Récupérer le rootDir (LSP si disponible, sinon CWD)
  local buf_name = vim.api.nvim_buf_get_name(0)
  local root_dir = (_G.lsp_cached_root and buf_name ~= "") and _G.lsp_cached_root(buf_name) or nil
  if not root_dir or root_dir == "" then
    root_dir = vim.fn.getcwd()
  end
  
  -- Find tous les fichiers .jar dans le rootDir (exclut généralement le cache/les dossiers cachés selon la config)
  -- On utilise vim.fs.find avec un pattern ou vim.fn.globpath
  local jar_pattern = root_dir .. "/**/*.jar"
  local jars = vim.fn.globpath(root_dir, "**/*.jar", true, true)

  if #jars == 0 then
    vim.notify("Aucun fichier .jar trouvé dans le projet", vim.log.levels.WARN)
    return
  end

  -- Raccourcir les chemins pour l'affichage (optionnel, plus propre)
  local jar_options = {}
  for _, path in ipairs(jars) do
    table.insert(jar_options, vim.fn.fnamemodify(path, ":."))
  end

  -- 2. Proposer la liste à l'utilisateur
  vim.ui.select(jar_options, {
    prompt = "Choisissez le JAR à lancer :",
    format_item = function(item)
      return "📦 " .. item
    end,
  }, function(selected_jar)
    -- Si l'utilisateur a annulé (Echap)
    if not selected_jar then
      vim.notify("Sélection annulée", vim.log.levels.WARN)
      return
    end

    -- 3. Suite de ton script avec le JAR sélectionné
    local args = vim.fn.input("Args (optionnel): ")
    local port = tonumber(vim.fn.input("JDWP port: ", "5005")) or 5005
    local suspend = vim.fn.input("Suspend at start? (y/n): ", "y"):lower() ~= "n" and "y" or "n"

    ensure_port_available(port, function(final_port)
      port = final_port

      local cmd = {
      "java",
      "-agentlib:jdwp=transport=dt_socket,server=y,suspend=" .. suspend .. ",address=" .. port,
      "-jar",
      selected_jar, -- Utilisation du jar choisi
    }
    
    if args ~= "" then
      for arg in args:gmatch("%S+") do
        table.insert(cmd, arg)
      end
    end

    vim.notify("Demarrage de la JVM en ecoute JDWP sur le port " .. port .. "...", vim.log.levels.INFO)

    local job_id = vim.fn.jobstart(cmd, {
      detach = true,
      on_exit = function(_, code)
        vim.notify("JVM terminee (code " .. code .. ")", vim.log.levels.INFO)
      end,
      on_stderr = function(_, data)
        if data then
          local msg = table.concat(data, "\n")
          if msg:match("%S") then
            vim.notify("[JVM] " .. msg, vim.log.levels.WARN)
          end
        end
      end,
    })

    if job_id <= 0 then
      vim.notify("Impossible de demarrer la JVM", vim.log.levels.ERROR)
      return
    end

    wait_for_port(port, function(open)
      if open then
        local ft = vim.bo.filetype
        local adapter_type = (ft == "kotlin") and "kotlin" or "java"
        local config = {
          type = adapter_type,
          request = "attach",
          name = "Attach to JVM listener (port " .. port .. ")",
          hostName = "127.0.0.1",
          port = port,
        }
        if adapter_type == "kotlin" then
          config.projectRoot = root_dir
          config.timeout = 30000
        end
        dap.run(config)
      else
        vim.notify("Le port " .. port .. " n'est pas ouvert apres 10s", vim.log.levels.ERROR)
      end
    end, 10000)
    end)
  end)
end
-- local function start_jvm_listener_and_attach()
--   local jar = vim.fn.input("Jar path: ", "", "file")
--   if jar == "" then
--     vim.notify("Aucun jar fourni", vim.log.levels.WARN)
--     return
--   end
--
--   local args = vim.fn.input("Args (optionnel): ")
--   local port = tonumber(vim.fn.input("JDWP port: ", "5005")) or 5005
--   local suspend = vim.fn.input("Suspend at start? (y/n): ", "y"):lower() ~= "n" and "y" or "n"
--
--   local cmd = {
--     "java",
--     "-agentlib:jdwp=transport=dt_socket,server=y,suspend=" .. suspend .. ",address=" .. port,
--     "-jar",
--     jar,
--   }
--   if args ~= "" then
--     for arg in args:gmatch("%S+") do
--       table.insert(cmd, arg)
--     end
--   end
--
--   vim.notify("Demarrage de la JVM en ecoute JDWP sur le port " .. port .. "...", vim.log.levels.INFO)
--
--   local job_id = vim.fn.jobstart(cmd, {
--     detach = true,
--     on_exit = function(_, code)
--       vim.notify("JVM terminee (code " .. code .. ")", vim.log.levels.INFO)
--     end,
--     on_stderr = function(_, data)
--       if data then
--         local msg = table.concat(data, "\n")
--         if msg:match("%S") then
--           vim.notify("[JVM] " .. msg, vim.log.levels.WARN)
--         end
--       end
--     end,
--   })
--
--   if job_id <= 0 then
--     vim.notify("Impossible de demarrer la JVM", vim.log.levels.ERROR)
--     return
--   end
--
--   wait_for_port(port, function(open)
--     if open then
--       local ft = vim.bo.filetype
--       local adapter_type = (ft == "kotlin") and "kotlin" or "java"
--       dap.run({
--         type = adapter_type,
--         request = "attach",
--         name = "Attach to JVM listener (port " .. port .. ")",
--         hostName = "127.0.0.1",
--         port = port,
--       })
--     else
--       vim.notify("Le port " .. port .. " n'est pas ouvert apres 10s", vim.log.levels.ERROR)
--     end
--   end, 10000)
-- end
--
-- ---------------------------------------------------------------------------
-- Keymaps debug
-- ---------------------------------------------------------------------------
-- Ces raccourcis reproduisent les habitudes d'IntelliJ / VS Code.

vim.keymap.set("n", "<F5>", dap.continue, { desc = "DAP continue / start" })
vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, { desc = "DAP toggle breakpoint" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "DAP step over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "DAP step into" })
vim.keymap.set("n", "<F12>", dap.step_out, { desc = "DAP step out" })

vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP toggle breakpoint" })
vim.keymap.set("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Condition: "))
end, { desc = "DAP conditional breakpoint" })
vim.keymap.set("n", "<leader>dL", function()
  dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, { desc = "DAP log point" })

vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "DAP REPL" })

-- Evaluation d'expressions via nvim-dap-ui (meilleure UI flottante).
local ok_dapui, dapui = pcall(require, "dapui")
if ok_dapui then
  vim.keymap.set("n", "<leader>de", function()
    dapui.eval(vim.fn.input("Expression: "))
  end, { desc = "DAP eval" })
  vim.keymap.set({ "n", "v" }, "<leader>dv", dapui.eval, { desc = "DAP eval selection" })
end

vim.keymap.set("n", "<leader>dk", dap.up, { desc = "DAP up stack" })
vim.keymap.set("n", "<leader>dj", dap.down, { desc = "DAP down stack" })
vim.keymap.set("n", "<leader>dp", dap.pause, { desc = "DAP pause" })
vim.keymap.set("n", "<leader>dR", dap.restart, { desc = "DAP restart" })
vim.keymap.set("n", "<leader>dq", dap.close, { desc = "DAP quit session" })
vim.keymap.set("n", "<leader>dC", dap.clear_breakpoints, { desc = "DAP clear breakpoints" })

-- Demarre une application JVM (jar) avec l'agent JDWP en ecoute, puis s'y
-- attache automatiquement. Equivaut a "Run > Debug" d'IntelliJ.
vim.keymap.set("n", "<leader>dS", start_jvm_listener_and_attach, { desc = "DAP start JVM listener & attach" })
