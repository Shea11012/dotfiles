local add, later = vim.pack.add, Config.later
local gh = function(p) return "https://github.com/" .. p end
local tools = require "tools"

vim.diagnostic.config {
  severity_sort = true,
  update_in_insert = false,
  float = { border = "rounded", source = true },
  virtual_text = { spacing = 2, source = "if_many" },
  jump = { float = true },
}

-- 只启用命令可执行的服务端；安装成功后可重复调用。
local function enable()
  local ready = {}
  for server in pairs(tools.lsp) do
    local cmd = (vim.lsp.config[server] or {}).cmd
    if type(cmd) == "table" then cmd = cmd[1] end
    if type(cmd) == "function" or (type(cmd) == "string" and vim.fn.executable(cmd) == 1) then
      ready[#ready + 1] = server
    end
  end
  if #ready > 0 then vim.lsp.enable(ready) end
end

local function warn(message) vim.notify(message, vim.log.levels.WARN, { title = "Tools" }) end

later(function()
  add { gh "mason-org/mason.nvim", gh "stevearc/conform.nvim" }

  -- 先把 Mason 的 bin 目录前置到 PATH，再初始化工具使用方。
  require("mason").setup { ui = { border = "rounded" } }

  local formatters, packages = {}, {}
  for _, spec in pairs(tools.lsp) do
    if spec.mason then packages[spec.mason] = true end
  end
  for name, spec in pairs(tools.format.tools) do
    if spec.mason then packages[spec.mason] = true end
    if spec.config then formatters[name] = spec.config end
  end

  require("conform").setup {
    default_format_opts = { lsp_format = "fallback" },
    formatters = formatters,
    formatters_by_ft = tools.format.by_ft,
    format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
  }

  local registry = require "mason-registry"
  registry:on("package:install:success", vim.schedule_wrap(enable))
  registry:on(
    "package:install:failed",
    vim.schedule_wrap(function(pkg)
      if packages[pkg.name] then warn("安装失败：" .. pkg.name .. "，请查看 :MasonLog") end
    end)
  )

  enable()
  registry.refresh(vim.schedule_wrap(function(success)
    if not success then warn "Mason registry 刷新失败，尝试使用本地缓存；详情见 :MasonLog" end
    for _, name in ipairs(vim.tbl_keys(packages)) do
      if registry.has_package(name) then
        local pkg = registry.get_package(name)
        if not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
      else
        warn("Mason registry 中未找到包：" .. name)
      end
    end
  end))
end)
