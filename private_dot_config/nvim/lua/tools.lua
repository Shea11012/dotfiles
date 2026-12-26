return {
  -- Neovim LSP 配置名 -> Mason 包；具体配置保留在 lsp/<name>.lua。
  -- mason = false 表示由系统或项目管理该工具。
  lsp = {
    gopls = { mason = "gopls" },
    lua_ls = { mason = "lua-language-server" },
    rust_analyzer = { mason = "rust-analyzer" },
    basedpyright = { mason = "basedpyright" },
    vtsls = { mason = "vtsls" },
    jsonls = { mason = "json-lsp" },
    shuck = { mason = "shuck" },
    tombi = { mason = "tombi" },
  },

  format = {
    -- Conform formatter 名 -> Mason 包及可选的 Conform 配置。
    tools = {
      biome = {
        mason = "biome",
        config = {
          -- 无项目配置时使用 Biome 默认值，不从缓冲区缩进选项生成参数。
          args = { "format", "--stdin-file-path", "$FILENAME" },
        },
      },
      stylua = { mason = "stylua" },
      ruff_format = { mason = "ruff" },
      kdlfmt = { mason = "kdlfmt" },
      tombi = { mason = "tombi" },
    },
    by_ft = {
      javascript = { "biome" },
      javascriptreact = { "biome" },
      typescript = { "biome" },
      typescriptreact = { "biome" },
      json = { "biome" },
      jsonc = { "biome" },
      lua = { "stylua" },
      python = { "ruff_format" },
      kdl = { "kdlfmt" },
      toml = { "tombi" },
    },
  },
}
