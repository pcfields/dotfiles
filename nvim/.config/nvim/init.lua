if vim.loader then
  vim.loader.enable()
end

-----------------------------------------------------
-- Load configuration
-----------------------------------------------------
require("pcf.config.version").assert_supported()
require("pcf.config.options")
require("pcf.config.keymaps")
require("pcf.config.diagnostics")
require("pcf.config.autocmds")

-----------------------------------------------------
-- Install plugin manager
-----------------------------------------------------
local plugin_manager = require("pcf.config.plugin-manager")

local function plugin(path)
  return require("pcf.plugins." .. path)
end

plugin_manager.setup({
  plugin("themes"),

  plugin("ai.copilot"),

  plugin("completion.blink"),

  plugin("debugging.dap"),

  plugin("editor.autopairs"),
  plugin("editor.code-indentation"),
  plugin("editor.comment"),
  plugin("editor.flash"),
  plugin("editor.nvim-surround"),
  plugin("editor.todo-comments"),
  plugin("editor.treesitter"),
  plugin("editor.trouble"),
  plugin("editor.ufo"),

  plugin("git.diffview"),
  plugin("git.gitsigns"),

  plugin("lsp.format"),
  plugin("lsp.lsp-config"),
  plugin("lsp.rustaceanvim"),

  plugin("navigation.mini-files"),
  plugin("navigation.neo-tree"),

  plugin("notes.obsidian"),
  plugin("notes.render-markdown"),

  plugin("testing.neo-test"),

  plugin("ui.lualine"),
  plugin("ui.noice"),
  plugin("ui.snacks"),
  plugin("ui.which-key"),

  plugin("utils.lazydev"),
}, {})
