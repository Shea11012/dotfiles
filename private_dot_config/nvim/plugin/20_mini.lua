require("mini.basics").setup {
  options = {
    extra_ui = true,
  },
  mappings = {
    windows = true,
  },
}

-- Keep floating windows opaque despite mini.basics' extra_ui defaults.
vim.o.winblend = 0

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
Config.later(MiniIcons.tweak_lsp_kind)

local starter = require "mini.starter"
starter.setup {
  evaluate_signle = true,
  items = {
    starter.sections.builtin_actions(),
    starter.sections.recent_files(10, false),
  },
  content_hooks = {
    starter.gen_hook.adding_bullet(),
    starter.gen_hook.indexing("all", { "builtin_actions" }),
    starter.gen_hook.padding(3, 2),
  },
}

require("mini.pairs").setup()
require("mini.surround").setup()

-- cmdline：自动补全（builtin pum）+ 命令名 autocorrect + 范围预览（autopeek）
-- 与 0.12 的 ui2 兼容（它只管补全，不管 cmdline 外观）
require("mini.cmdline").setup()

-- picker 交给 snacks.nvim（它同时接管 vim.ui.select）；mini.pick/mini.extra 不再启用

require("mini.statuscolumn").setup()
require("mini.statusline").setup()
require("mini.tabline").setup()
