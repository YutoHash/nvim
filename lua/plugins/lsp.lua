-- Configuration LSP standard (Neovim 0.11+).
--
-- Principe :
--   * vim.lsp.config() definit la configuration d'un serveur.
--   * vim.lsp.enable() active automatiquement les serveurs listes pour leurs
--     filetypes respectifs.
--   * kotlin-lsp n'etant pas dans nvim-lspconfig, on le demarre manuellement
--     dans un autocmd FileType kotlin via vim.lsp.start().
--   * jdtls est gere par nvim-jdtls (voir lua/plugins/jdtls.lua).

-- ---------------------------------------------------------------------------
-- Capacites globales
-- ---------------------------------------------------------------------------
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if ok_cmp then
  capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
end

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- ---------------------------------------------------------------------------
-- Cache et detection de la racine du projet
-- ---------------------------------------------------------------------------
local root_cache = {}

local function parent_dir(path)
  local parent = vim.fn.fnamemodify(path, ":h")
  if parent == path then
    return nil
  end
  return parent
end

local function find_upward(start_dir, names)
  local dir = start_dir
  while dir do
    for _, name in ipairs(names) do
      local candidate = dir .. "/" .. name
      if vim.fn.filereadable(candidate) == 1 or vim.fn.isdirectory(candidate) == 1 then
        return dir, name
      end
    end
    dir = parent_dir(dir)
  end
  return nil
end

local function is_maven_parent(pom_path)
  if vim.fn.filereadable(pom_path) ~= 1 then
    return false
  end
  local ok, content = pcall(vim.fn.readfile, pom_path)
  if not ok or not content then
    return false
  end
  local text = table.concat(content, "\n")
  return text:match("<%s*modules%s*>") ~= nil
end

-- Detecte la racine du projet pour Maven/Gradle mono ou multi-module.
local function find_project_root(file_path)
  if not file_path or file_path == "" then
    file_path = vim.fn.getcwd()
  end

  local start_dir = vim.fn.fnamemodify(file_path, ":p:h")

  -- Gradle multi-module
  local settings_dir = find_upward(start_dir, { "settings.gradle", "settings.gradle.kts" })
  if settings_dir then
    return settings_dir
  end

  -- Gradle mono-module
  local gradlew_dir = find_upward(start_dir, { "gradlew" })
  if gradlew_dir then
    return gradlew_dir
  end

  local gradle_build_dir = find_upward(start_dir, { "build.gradle", "build.gradle.kts" })
  if gradle_build_dir then
    local git_dir = find_upward(start_dir, { ".git" })
    if git_dir and git_dir == gradle_build_dir then
      return git_dir
    end
    return gradle_build_dir
  end

  -- Maven : remonter jusqu'au pom.xml parent multi-module.
  local dir = start_dir
  local nearest_pom_dir = nil
  while dir do
    local pom = dir .. "/pom.xml"
    if vim.fn.filereadable(pom) == 1 then
      nearest_pom_dir = dir
      if is_maven_parent(pom) then
        return dir
      end
    end
    dir = parent_dir(dir)
  end

  -- Maven mono-module
  if nearest_pom_dir then
    return nearest_pom_dir
  end

  -- Fallback Git
  local git_dir = find_upward(start_dir, { ".git" })
  if git_dir then
    return git_dir
  end

  return start_dir
end

local function cached_root(file_path)
  if not file_path then
    file_path = vim.fn.expand("%:p")
  end
  if file_path == "" then
    file_path = vim.fn.getcwd()
  end
  local abs_path = vim.fn.fnamemodify(file_path, ":p")

  if root_cache[abs_path] then
    return root_cache[abs_path]
  end

  local root = find_project_root(abs_path)
  root_cache[abs_path] = root
  return root
end

-- Expose pour les autres modules.
_G.lsp_find_project_root = find_project_root
_G.lsp_cached_root = cached_root

local function invalidate_root_cache(path)
  if not path then
    root_cache = {}
    return
  end

  local abs_path = vim.fn.fnamemodify(path, ":p")
  root_cache[abs_path] = nil

  local dir = vim.fn.fnamemodify(abs_path, ":h")
  for key, _ in pairs(root_cache) do
    if key:sub(1, #dir) == dir then
      root_cache[key] = nil
    end
  end
end

-- ---------------------------------------------------------------------------
-- Detection du JDK
-- ---------------------------------------------------------------------------
local function detect_jdk()
  if vim.env.JAVA_HOME and vim.fn.isdirectory(vim.env.JAVA_HOME) == 1 then
    return vim.env.JAVA_HOME
  end
  local ok, home = pcall(vim.fn.system, { "/usr/libexec/java_home" })
  if ok and home then
    home = vim.trim(home)
    if vim.fn.isdirectory(home) == 1 then
      return home
    end
  end
  return nil
end

local jdk_home = detect_jdk()

-- ---------------------------------------------------------------------------
-- Configurations des serveurs standards
-- ---------------------------------------------------------------------------
-- lua_ls est configure par lazydev.nvim (voir lua/plugins/lazydev.lua).
-- On ne definit ici que les options complementaires non gerees par lazydev.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.config("ts_ls", {})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      schemas = {
        kubernetes = "*.k8s.yaml",
      },
      format = { enable = true },
    },
  },
})

vim.lsp.config("terraformls", {})
vim.lsp.config("bashls", {})
vim.lsp.config("dockerls", {})
vim.lsp.config("ansiblels", {})

-- ---------------------------------------------------------------------------
-- Configuration de kotlin-lsp
-- ---------------------------------------------------------------------------
-- kotlin-lsp (officiel JetBrains) n'est pas dans nvim-lspconfig. On definit
-- sa config via vim.lsp.config() et on le demarre manuellement dans l'autocmd
-- FileType kotlin ci-dessous.
vim.lsp.config("kotlin-lsp", {
  cmd = { "kotlin-lsp", "--stdio" },
  filetypes = { "kotlin" },
  root_dir = function(bufnr)
    -- Defensif : bufnr peut etre 0 (buffer courant) ou nil dans certains
    -- contextes ; nvim_buf_get_name(0) renvoie le nom du buffer courant.
    bufnr = bufnr or 0
    local name = vim.api.nvim_buf_get_name(bufnr)
    if not name or name == "" then
      name = vim.api.nvim_buf_get_name(0)
    end
    local root = cached_root(name)
    if not root or root == "" then
      root = vim.fn.getcwd()
    end
    return root
  end,
  settings = {
    intellij = {
      jdkForSymbolResolution = jdk_home,
      buildTool = vim.NIL,
      additionalJvmArgs = { "-Xmx4g" },
    },
    ["jetbrains.kotlin"] = {
      hints = {
        parameters = true,
        parametersCompiled = true,
        types = {
          property = true,
          variable = true,
          functionReturn = true,
          functionParameter = true,
        },
      },
    },
  },
})

-- Activation des serveurs standards (hors kotlin-lsp, gere manuellement
-- ci-dessous pour garantir que root_dir est une string resolue).
vim.lsp.enable({
  "lua_ls",
  "ts_ls",
  "yamlls",
  "terraformls",
  "bashls",
  "dockerls",
  "ansiblels",
})

-- kotlin-lsp ne supporte qu'une seule instance par workspace. Les processus
-- intellij-server qui retiennent le lock RocksDB empechent tout nouveau
-- demarrage. On tue donc tous les processus intellij-server existants avant
-- d'en lancer un nouveau pour le projet courant, et on attend qu'ils soient
-- reellement termines.
local function kill_existing_kotlin_lsp()
  local function list_pids()
    local ok, output = pcall(vim.fn.system, "ps -eo pid,comm | grep intellij-server")
    if not ok or vim.v.shell_error ~= 0 or not output then
      return {}
    end
    local pids = {}
    for line in output:gmatch("[^\n]+") do
      local pid_str = line:match("^%s*(%d+)")
      local pid = tonumber(pid_str)
      if pid then
        table.insert(pids, pid)
      end
    end
    return pids
  end

  local pids = list_pids()
  if #pids == 0 then
    return
  end

  for _, pid in ipairs(pids) do
    vim.fn.system("kill -9 " .. pid)
  end

  -- Attendre que les processus disparaissent (max 2s).
  local waited = 0
  while waited < 2000 do
    pids = list_pids()
    if #pids == 0 then
      return
    end
    vim.wait(100)
    waited = waited + 100
  end
end

-- Arret propre de kotlin-lsp a la fermeture de Neovim.
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    for _, client in ipairs(vim.lsp.get_clients({ name = "kotlin-lsp" })) do
      client:stop(true)
    end
  end,
})

-- Demarrage manuel de kotlin-lsp. Le root_dir est resolu ici en string
-- concrete avant d'etre passe a vim.lsp.start(), evitant le hash de
-- workspace vide observe precedemment.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "kotlin",
  callback = function(args)
    local base = vim.lsp.config["kotlin-lsp"]
    if not base then
      return
    end

    local existing = vim.lsp.get_clients({ bufnr = args.buf, name = "kotlin-lsp" })
    if #existing > 0 then
      return
    end

    local bufnr = args.buf
    local name = vim.api.nvim_buf_get_name(bufnr)
    if not name or name == "" then
      name = vim.api.nvim_buf_get_name(0)
    end

    local root = cached_root(name)
    if not root or root == "" then
      root = vim.fn.getcwd()
    end

    -- Log le demarrage pour diagnostic des cas ou le LSP ne s'attache pas.
    local log_path = vim.fn.stdpath("cache") .. "/kotlin-lsp-start.log"
    local f = io.open(log_path, "a")
    if f then
      f:write(string.format(
        "[%s] bufnr=%s name=%q root=%q cwd=%q existing=%d\n",
        os.date("%Y-%m-%d %H:%M:%S"),
        tostring(bufnr),
        name,
        root,
        vim.fn.getcwd(),
        #vim.lsp.get_clients({ name = "kotlin-lsp" })
      ))
      f:close()
    end

    -- Reutilise un client kotlin-lsp existant pour le meme workspace sans le
    -- tuer. Cela evite de redemarrer le serveur a chaque fichier Kotlin ouvert.
    local existing_clients = vim.lsp.get_clients({ name = "kotlin-lsp" })
    for _, client in ipairs(existing_clients) do
      if client.config.root_dir == root and client.initialized then
        vim.lsp.buf_attach_client(bufnr, client.id)
        return
      end
    end

    -- Aucun client utilisable : nettoie les processus qui retiennent le lock
    -- RocksDB, puis demarre un nouveau serveur.
    kill_existing_kotlin_lsp()

    local cfg = vim.tbl_deep_extend("force", base, {
      root_dir = root,
    })
    vim.lsp.start(cfg, {
      bufnr = bufnr,
      reuse_client = function(client, config)
        return client.name == config.name and client.config.root_dir == config.root_dir
      end,
    })
  end,
})

-- ---------------------------------------------------------------------------
-- Invalidation du cache et notification LSP
-- ---------------------------------------------------------------------------
local build_files = {
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
  "gradle.properties",
}

local debounce_timers = {}

local function notify_lsp_clients(bufnr)
  bufnr = bufnr or 0
  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  if #clients == 0 then
    local root = cached_root(vim.api.nvim_buf_get_name(bufnr))
    clients = vim.lsp.get_clients()
    local filtered = {}
    for _, client in ipairs(clients) do
      local croot = client.config.root_dir
      if croot and root and croot:sub(1, #root) == root then
        table.insert(filtered, client)
      end
    end
    clients = filtered
  end

  for _, client in ipairs(clients) do
    if client.supports_method("workspace/didChangeConfiguration") then
      client.notify("workspace/didChangeConfiguration", {
        settings = client.config.settings or {},
      })
    end
  end
end

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  pattern = build_files,
  callback = function(args)
    local buf_path = vim.api.nvim_buf_get_name(args.buf)
    if buf_path == "" then
      return
    end

    invalidate_root_cache(buf_path)

    local timer = debounce_timers[args.buf]
    if timer then
      timer:stop()
      timer:close()
    end

    local uv = vim.uv or vim.loop
    timer = uv.new_timer()
    debounce_timers[args.buf] = timer
    timer:start(500, 0, vim.schedule_wrap(function()
      debounce_timers[args.buf] = nil
      notify_lsp_clients(args.buf)
    end))
  end,
})

vim.api.nvim_create_autocmd("DirChanged", {
  callback = function()
    invalidate_root_cache(nil)
  end,
})
