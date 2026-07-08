-- Configuration LSP moderne (Neovim 0.11+).
--
-- On utilise l'API native vim.lsp.config / vim.lsp.enable. L'ancienne API
-- lspconfig.setup() n'est plus necessaire. nvim-lspconfig est tout de meme
-- installe car il fournit les configurations par defaut dans son dossier lsp/.
--
-- Principe :
--   1. vim.lsp.config("*", ...) s'applique a TOUS les serveurs.
--   2. vim.lsp.config("nom-du-serveur", ...) surcharge pour un serveur.
--   3. vim.lsp.enable({ ... }) active les serveurs listes.
--
-- Les binaires des serveurs doivent etre dans ~/.local/bin (voir init.lua qui
-- ajoute ce dossier au PATH, et scripts/mason-to-local-bin.sh qui cree les
-- wrappers depuis Mason).

-- ---------------------------------------------------------------------------
-- Capacites globales
-- ---------------------------------------------------------------------------
-- Capacites de base du protocole LSP, enrichies par cmp_nvim_lsp si le plugin
-- de completion est installe (completion, snippet, resolve, etc.).
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if ok_cmp then
  capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
end

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- ---------------------------------------------------------------------------
-- yamlls : YAML, avec schema Kubernetes pour les fichiers *.k8s.yaml
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- lua_ls : Lua (utilise pour configurer Neovim lui-meme)
-- ---------------------------------------------------------------------------
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = {
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false,
      },
      telemetry = { enable = false },
    },
  },
})

-- ---------------------------------------------------------------------------
-- kotlin-lsp : serveur officiel JetBrains pour Kotlin
-- ---------------------------------------------------------------------------
-- Ce serveur n'est PAS dans nvim-lspconfig, donc on le configure a la main.
-- Il est base sur IntelliJ IDEA : il importe le projet Gradle/Maven et peut
-- mettre du temps a demarrer (notifications visibles via fidget.nvim).

-- Detection du JDK : utilise JAVA_HOME, sinon /usr/libexec/java_home (macOS).
-- Le JDK est necessaire pour resoudre les symboles du JDK et de la stdlib.
local function kotlin_lsp_jdk()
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

local jdk_home = kotlin_lsp_jdk()

vim.lsp.config("kotlin-lsp", {
  cmd = { "kotlin-lsp", "--stdio" },
  filetypes = { "kotlin" },
  -- Ordre de priorite pour trouver la racine du projet. L'objectif est de
  -- choisir la racine d'un projet multi-module (settings.gradle) plutot que
  -- celle d'un sous-module (build.gradle).
  root_markers = {
    "workspace.json",          -- Export explicite du workspace JetBrains
    "settings.gradle",         -- Gradle multi-module
    "settings.gradle.kts",     -- Gradle multi-module (KTS)
    "gradlew",                 -- Racine Gradle (meme sans settings.gradle)
    ".git",                    -- Racine du repo Git
    "build.gradle",            -- Gradle mono-module
    "build.gradle.kts",        -- Gradle mono-module (KTS)
    "pom.xml",                 -- Maven
  },
  settings = {
    intellij = {
      -- JDK utilise pour la resolution des symboles (JDK standard + stdlib).
      -- Sans cette option, hover / goto definition sur println, String, Int,
      -- Thread.sleep, etc. retournent "No information available".
      jdkForSymbolResolution = jdk_home,
      -- Importeur automatique (gradle / maven / none). vim.NIL = laisser le
      -- serveur choisir en fonction des fichiers presents.
      buildTool = vim.NIL,
      -- Memoire JVM allouee au serveur. Augmenter si le projet est tres gros.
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

-- ---------------------------------------------------------------------------
-- Activation des serveurs
-- ---------------------------------------------------------------------------
vim.lsp.enable({
  "angularls",    -- Angular
  "ts_ls",        -- TypeScript / JavaScript
  "jdtls",        -- Java
  "kotlin-lsp",   -- Kotlin (JetBrains)
  "terraformls",  -- Terraform / HCL
  "yamlls",       -- YAML
  "bashls",       -- Bash
  "dockerls",     -- Dockerfile
  "ansiblels",    -- Ansible
  "lua_ls",       -- Lua
})
