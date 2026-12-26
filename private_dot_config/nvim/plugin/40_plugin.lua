local add = vim.pack.add
local now_if_args, later, on_filetype = Config.now_if_args, Config.later, Config.on_filetype
local gh = function(p) return "https://github.com/" .. p end

-- 按键提示：内置预设包含操作符、移动和文本对象。
add { gh "folke/which-key.nvim" }
require("which-key").setup {
  delay = 300,
  spec = {
    { "<Leader>l", group = "LSP" },
    { "<Leader>f", group = "Files / Picker" },
    { "<Leader>w", group = "Window" },
    { "<Leader>t", group = "Terminal" },
  },
}

later(function() require("im-switch").setup() end)

now_if_args(function()
  add { gh "folke/tokyonight.nvim" }
  vim.cmd "colorscheme tokyonight-moon"
end)

later(function()
  add { gh "mikavilpas/yazi.nvim", gh "nvim-lua/plenary.nvim" }
  require("yazi").setup {}
end)

-- completion
now_if_args(function()
  add { gh "Saghen/blink.lib", gh "Saghen/blink.cmp", gh "rafamadriz/friendly-snippets" }

  local cmp = require "blink.cmp"

  -- v2 的 native fuzzy 库需要本地编译一次（cargo）；已构建过时是 no-op
  cmp.build():pwait()

  cmp.setup {
    -- 'super-tab'：Tab 接受当前项（没选中则选第一个再接受），snippet 活跃时先跳占位符
    keymap = { preset = "super-tab" },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 300 },
    },
    signature = { enabled = true },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    -- cmdline 补全交给 mini.cmdline（避免两套补全抢 builtin pum）
    cmdline = { enabled = false },
  }

  -- 把 blink 的补全能力告诉所有 LSP server（要在 client 启动前设置）
  vim.lsp.config("*", { capabilities = cmp.get_lsp_capabilities() })
end)

-- picker / terminal
now_if_args(function()
  add { gh "folke/snacks.nvim" }

  require("snacks").setup {
    picker = { enabled = true },
    -- 只启用 picker 和 terminal，其余模块全部关掉
    bigfile = { enabled = false },
    explorer = { enabled = false },
    git = { enabled = false },
    gitbrowse = { enabled = false },
    indent = { enabled = false },
    input = { enabled = false },
    lazygit = { enabled = false },
    notifier = { enabled = false },
    profiler = { enabled = false },
    quickfile = { enabled = false },
    scope = { enabled = false },
    scratch = { enabled = false },
    statuscolumn = { enabled = false },
    terminal = { enabled = true },
    words = { enabled = false },
    zen = { enabled = false },
  }
end)

-- HTTP Client: load after blink.cmp and snacks.nvim.
now_if_args(function()
  -- Configure keymaps before the plugin attaches to existing HTTP buffers.
  add({ gh "poste-nvim/poste-http.nvim" }, { load = false })
  require("poste-http").setup {
    keymaps = {
      -- Replace the default <leader>l in after/ftplugin/poste_http.lua.
      http_source = { show_history = false },
    },
  }
  vim.cmd.packadd "poste-http.nvim"
end)
