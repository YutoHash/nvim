-- Configuration Java via nvim-jdtls.
--
-- nvim-jdtls est le wrapper recommande pour jdtls. Il offre plus de controle
-- que lspconfig.jdtls.setup(), notamment pour le data directory, les bundles
-- de debug, et les commandes Java specifiques.

local ok, jdtls = pcall(require, "jdtls")
if not ok then
  return
end

local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
local capabilities = vim.lsp.protocol.make_client_capabilities()
if ok_cmp then
  capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
end

-- Reutilise la detection de racine du module LSP.
local cached_root = _G.lsp_cached_root or function(file_path)
  return vim.fs.root(file_path or vim.fn.getcwd(), { ".git", "pom.xml", "build.gradle", "build.gradle.kts" })
end

-- Data directory dedie par projet pour eviter les reindexations.
local function jdtls_data_dir(root_dir)
  local cache = vim.fn.stdpath("cache")
  local hash = vim.fn.sha256(root_dir):sub(1, 16)
  local project_name = vim.fn.fnamemodify(root_dir, ":t")
  return cache .. "/jdtls/workspace/" .. project_name .. "_" .. hash
end

-- Bundles java-debug pour le support DAP Java.
local function java_debug_bundles()
  local java_debug_dir = vim.fn.expand("~/.local/share/nvim/dap-adapters/java-debug")
  local jars = vim.fn.glob(java_debug_dir .. "/com.microsoft.java.debug.plugin-*.jar", true, true)
  return jars
end

local function on_attach(client, bufnr)
  -- Keymaps specifiques Java
  local function opts(desc)
    return { buffer = bufnr, desc = desc }
  end

  vim.keymap.set("n", "<leader>co", jdtls.organize_imports, opts("Organize imports"))
  vim.keymap.set("n", "<leader>cv", jdtls.extract_variable, opts("Extract variable"))
  vim.keymap.set("v", "<leader>cv", function()
    jdtls.extract_variable(true)
  end, opts("Extract variable"))
  vim.keymap.set("n", "<leader>cc", jdtls.extract_constant, opts("Extract constant"))
  vim.keymap.set("v", "<leader>cc", function()
    jdtls.extract_constant(true)
  end, opts("Extract constant"))
  vim.keymap.set("v", "<leader>cm", function()
    jdtls.extract_method(true)
  end, opts("Extract method"))

  -- Test / debug
  vim.keymap.set("n", "<leader>dt", jdtls.test_class, opts("Test class"))
  vim.keymap.set("n", "<leader>dT", jdtls.test_nearest_method, opts("Test nearest method"))

  -- Refresh codelens
  if client.supports_method("textDocument/codeLens") then
    vim.lsp.codelens.refresh()
    vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "InsertLeave" }, {
      buffer = bufnr,
      callback = vim.lsp.codelens.refresh,
    })
  end
end

local function build_config()
  local buf_name = vim.api.nvim_buf_get_name(0)
  local root_dir = cached_root(buf_name)
  if not root_dir then
    return nil
  end

  return {
    cmd = {
      "jdtls",
      "-data",
      jdtls_data_dir(root_dir),
    },
    root_dir = root_dir,
    settings = {
      java = {
        signatureHelp = { enabled = true },
        contentProvider = { preferred = "fernflower" },
        completion = {
          favoriteStaticMembers = {
            "org.assertj.core.api.Assertions.*",
            "org.junit.Assert.*",
            "org.junit.Assume.*",
            "org.junit.jupiter.api.Assertions.*",
            "org.junit.jupiter.api.Assumptions.*",
            "org.junit.jupiter.api.DynamicContainer.*",
            "org.junit.jupiter.api.DynamicTest.*",
            "org.mockito.Mockito.*",
            "org.mockito.ArgumentMatchers.*",
            "org.mockito.Answers.*",
          },
          filteredTypes = {
            "com.sun.*",
            "io.micrometer.shaded.*",
            "java.awt.*",
            "jdk.*",
            "sun.*",
          },
        },
        sources = {
          organizeImports = {
            starThreshold = 9999,
            staticStarThreshold = 9999,
          },
        },
        codeGeneration = {
          toString = {
            template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
          },
          hashCodeEquals = {
            useJava7Objects = true,
          },
          useBlocks = true,
        },
        configuration = {
          updateBuildConfiguration = "interactive",
        },
        format = {
          enabled = true,
        },
        import = {
          maven = {
            enabled = true,
          },
          gradle = {
            enabled = true,
          },
        },
      },
    },
    init_options = {
      bundles = java_debug_bundles(),
    },
    capabilities = capabilities,
    on_attach = on_attach,
  }
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "java",
  callback = function()
    local config = build_config()
    if config then
      jdtls.start_or_attach(config)
    end
  end,
})
