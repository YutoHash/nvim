local ok, telescope = pcall(require, "telescope")
if not ok then
  return
end

local actions = require("telescope.actions")

pcall(telescope.load_extension, "fzf")

-- Charge l'extension ui-select apres le setup.
vim.schedule(function()
  pcall(telescope.load_extension, "ui-select")
end)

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
    mappings = {
      i = {
        ["<C-j>"] = actions.move_selection_next,
        ["<C-k>"] = actions.move_selection_previous,
        ["<C-c>"] = actions.close,
      },
      n = {
        ["<C-c>"] = actions.close,
      },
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
  extensions = {
    fzf = {
      fuzzy = true,
      override_generic_sorter = true,
      override_file_sorter = true,
      case_mode = "smart_case",
    },
  },
})
