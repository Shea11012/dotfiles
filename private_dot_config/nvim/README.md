# Neovim 配置与目录加载顺序

本配置使用 Neovim 0.12 的 `vim.pack` 管理插件。本文依据本机 Neovim 0.12.6 的帮助文档整理，描述正常启动时的行为；`--clean`、`-u NONE`、`--noplugin` 等启动参数会改变加载流程。

## 1. 启动时的加载顺序

```text
Neovim 内置初始化、处理 --cmd 参数
  ↓
启用 ftplugin / indent 加载器（注册 FileType 自动命令）
  ↓
读取用户 init.lua
  ↓
启用文件类型检测（加载 filetype.lua、ftdetect/ 中的检测规则）
启用传统 syntax 高亮机制
  ↓
加载 runtimepath 中普通目录的 plugin/ 脚本
  ↓
加载 pack/*/start/* 包中的插件脚本
  ↓
加载 after/plugin/ 脚本
  ↓
读取启动时指定的文件，触发文件检测和 FileType 等事件
  ↓
执行 -c / +cmd 启动命令
  ↓
触发 VimEnter
```

这是默认启动主流程。若 `init.lua` 或插件主动打开文件、执行 `runtime`、加载包或触发事件，相关操作会在调用处发生。异步任务和延迟回调也不属于这条严格的串行顺序。

普通 `plugin/` 加载阶段有这些规则：

- 按运行时路径的顺序搜索各个 `plugin/` 目录，包括子目录。
- 对每个运行时目录，先加载 `.vim`，再加载 `.lua`；各自按文件名排序。
- 数字前缀适合控制同一目录内同类脚本的顺序，但不会跨目录、跨加载阶段进行全局排序。
- `after/plugin/` 是后续独立阶段，晚于普通插件脚本和自动加载的 `start` 包。
- 脚本中注册自动命令或安排延迟任务，并不代表其中的回调已经执行。

参考：`:help startup`、`:help load-plugins`。

## 2. runtimepath 与 after 的含义

`runtimepath` 是 Neovim 查找运行时文件的路径列表。默认布局可以简化为：

```text
用户配置目录：~/.config/nvim
系统配置目录
用户数据目录：~/.local/share/nvim/site
系统数据目录
Neovim 自带运行时：$VIMRUNTIME
系统数据目录的 after/
用户数据目录的 after/
系统配置目录的 after/
用户配置目录的 after/：~/.config/nvim/after
```

具体路径受 XDG 环境变量和插件加载方式影响。默认的 `after/` 路径按对应普通路径的反向顺序排列，使用户能够补充或覆盖较早加载的设置。插件管理器可以继续修改这些路径。

`after/` 自身不是一个“启动结束时递归执行所有文件”的目录。它作为独立的运行时根目录参与搜索，因此：

- `after/plugin/` 在启动的插件加载阶段执行。
- `after/ftplugin/` 在对应文件类型加载时执行。
- `after/indent/` 在对应文件类型的缩进脚本加载时执行。
- `after/syntax/` 在对应语法规则加载时执行。
- `after/lsp/` 在解析对应 LSP 配置时参与合并。

也不能把“路径排在后面”理解成“所有资源都最后覆盖”：有的加载器执行所有匹配文件，有的只取第一个，有的按专门规则合并。例如 Lua 模块通常取首个匹配项，LSP 配置则会合并。

`pack/*/start/*` 还参与运行时搜索，但不一定显式显示在 `:set runtimepath?` 中。检查实际可用路径时，可以使用 `nvim_list_runtime_paths()` 和 `nvim_get_runtime_file()`。

参考：`:help 'runtimepath'`、`:help after-directory`、`:help runtime-search-path`。

## 3. 常见目录分别何时生效

下表的路径相对于一个运行时根目录；它们可以来自用户配置、Neovim 内置运行时或插件。

| 文件或目录 | 触发方式 / 加载时机 | 用途与注意事项 |
|---|---|---|
| `init.lua` / `init.vim` | 启动时读取用户配置 | 配置入口，二者选其一；并不会自动执行整个 `lua/` 目录 |
| `plugin/` | 启动时自动加载；动态加载插件包时也可执行 | 通用选项、快捷键、插件初始化、自动命令 |
| `after/plugin/` | 普通插件脚本和 `start` 包之后 | 较晚执行的配置；不能保证晚于所有延迟回调 |
| `lua/` | 调用 `require()` 等加载函数时 | Lua 模块；例如 `require("im-switch")` 查找 `lua/im-switch.lua` 或 `lua/im-switch/init.lua` |
| `ftdetect/` | 启用文件类型检测或加载相应插件包时读取规则 | 通常注册检测规则；读取规则和检测具体文件是两个阶段。自定义类型也可用 `vim.filetype.add()` |
| `ftplugin/<filetype>.lua` / `.vim` | `FileType` 事件触发时 | 缓冲区局部选项、局部映射、语言相关操作 |
| `after/ftplugin/<filetype>.lua` / `.vim` | 对应普通 ftplugin 之后 | 补充或覆盖默认文件类型设置 |
| `indent/<filetype>.lua` / `.vim` | `FileType` 事件触发时，由缩进加载器处理 | 自动缩进逻辑，如 `indentexpr`；不等同于格式化器配置 |
| `after/indent/<filetype>.lua` / `.vim` | 对应普通缩进脚本之后 | 补充或覆盖自动缩进逻辑 |
| `syntax/` | 传统语法高亮机制加载对应语法时 | Vim 正则语法规则，与 Tree-sitter 是不同机制 |
| `after/syntax/` | 对应普通语法规则之后 | 补充或修改传统语法高亮 |
| `colors/` | 执行 `:colorscheme <name>` 时 | 配色方案；主题切换后的自定义高亮通常用 `ColorScheme` 自动命令维护 |
| `lsp/<name>.lua` | 访问、解析相应 LSP 配置时 | 返回服务端配置表；仅放置文件不会自动启动服务端，还需要 `vim.lsp.enable()` 等操作 |
| `after/lsp/<name>.lua` | 解析相应 LSP 配置时 | 覆盖较早提供的 LSP 配置 |
| `autoload/` | 调用对应的 Vimscript 自动加载函数时 | 如 `foo#bar()` 对应 `autoload/foo.vim`；Lua 通常使用 `lua/` 和 `require()` |
| `compiler/` | 执行 `:compiler <name>` 时 | 设置 `makeprg`、`errorformat` 等编译相关选项 |
| `parser/` | Tree-sitter 请求对应语言解析器时 | 存放解析器动态库，不是启动时执行的 Lua 脚本 |
| `queries/<language>/` | Tree-sitter 请求对应查询时 | 高亮、文本对象、注入等查询；默认使用首个匹配查询，扩展查询需遵循 `; extends` 等规则 |
| `doc/` | 使用 `:help` 查询时 | 帮助文档和 tags 索引，不自动执行 |
| `spell/`、`keymap/` | 启用对应拼写语言或输入映射时 | 按需使用的数据和规则 |
| `pack/*/start/*/` | 正常启动的包加载阶段 | 自动加载包；其中仍可包含 `plugin/`、`lua/`、`ftplugin/` 等目录 |
| `pack/*/opt/*/` | `:packadd` 或插件管理器显式加载时 | 可选包；本配置的 `vim.pack` 将插件安装在数据目录下的 `site/pack/core/opt/` |

Lua 的 `require()` 通常只执行模块一次，后续调用使用 `package.loaded` 缓存。因此，`after/lua/foo.lua` 并不是覆盖已经加载的 `lua/foo.lua` 的可靠方式。

LSP 配置的合并优先级从低到高为：

```text
vim.lsp.config("*", ...)
  → runtimepath 中的 lsp/<name>.lua
  → after/lsp/<name>.lua
  → vim.lsp.config("<name>", ...) 等显式配置
```

参考：`:help lua-module-load`、`:help filetypes`、`:help lsp-config-merge`、`:help treesitter-query`、`:help packages`。

## 4. 打开文件后的文件类型加载

以打开 `example.js` 为例，主要流程为：

```text
读取 / 新建文件
  ↓
文件类型检测将 filetype 设为 javascript
  ↓
触发 FileType 事件
  ├─ ftplugin 加载器：普通 ftplugin/javascript.* → after/ftplugin/javascript.*
  ├─ indent 加载器：普通 indent/javascript.* → after/indent/javascript.*
  └─ 其他匹配的 FileType 自动命令
```

`FileType` 自动命令按注册顺序执行。默认启动时，内置的 ftplugin 和 indent 加载器在读取 `init.lua` 前就已注册；本配置在 `after/plugin/indent.lua` 中注册的回调通常会在它们之后执行。若其他配置重新注册加载器、嵌套触发事件或安排异步工作，实际顺序可能变化。

需要注意：`after/ftplugin/` 只保证在 ftplugin 加载流程中靠后，不能据此推断它晚于后续所有 indent 脚本或其他自动命令。

对局部设置使用 `vim.opt_local`，局部映射指定 `buffer`。文件类型插件通常通过 `b:undo_ftplugin` 记录撤销命令，缩进脚本使用 `b:undo_indent`，以便同一缓冲区切换文件类型时清理原设置。

本配置的 `after/plugin/indent.lua` 用一个自动命令管理 JS、TS、JSX、TSX、JSON、JSONC 的共同缩进，并追加 `b:undo_ftplugin`。这适合多个文件类型共用相同设置的情况；单个语言的独立配置可以放到 `after/ftplugin/<filetype>.lua`。

`.editorconfig`、modeline、插件或 LSP 后续仍可能修改局部选项。最终值应通过 `:verbose setlocal` 检查，而不是只看某个目录的位置。

## 5. 本配置的文件分工与执行顺序

```text
~/.config/nvim/
├── init.lua                  # 加载 mini.nvim，设置 UI，定义 Config 加载辅助函数
├── plugin/
│   ├── 10_options.lua        # 通用选项
│   ├── 20_mini.lua           # mini.nvim 模块
│   ├── 30_keymap.lua         # 快捷键
│   ├── 35_treesitter.lua     # Tree-sitter 配置及 FileType 自动命令
│   ├── 40_plugin.lua         # 补全、选择器等插件配置
│   └── 45_tools.lua          # Mason 安装、LSP 启用、Conform 初始化
├── after/
│   └── plugin/
│       └── indent.lua        # 较晚注册共用的 FileType 缩进回调
├── lua/
│   ├── im-switch.lua         # require("im-switch") 时加载
│   └── tools.lua             # LSP 与格式化工具的统一声明
├── lsp/
│   ├── basedpyright.lua
│   ├── gopls.lua
│   ├── jsonls.lua
│   ├── lua_ls.lua
│   ├── rust_analyzer.lua
│   └── vtsls.lua             # 这些文件在解析对应 LSP 配置时读取
├── .stylua.toml              # StyLua 配置，由格式化器读取
└── nvim-pack-lock.json       # vim.pack 插件版本锁定文件
```

本地启动脚本顺序是：

```text
init.lua
  → plugin/10_options.lua
  → plugin/20_mini.lua
  → plugin/30_keymap.lua
  → plugin/35_treesitter.lua
  → plugin/40_plugin.lua
  → plugin/45_tools.lua
  → after/plugin/indent.lua
```

该列表只展示本地文件的相对顺序。期间还会执行内置和第三方插件脚本；显式调用加载函数也会插入额外工作。

`init.lua` 定义了基于 `mini.misc.safely()` 的辅助函数：

| 辅助函数 | 实际行为 |
|---|---|
| `Config.now(f)` | 立即执行 |
| `Config.later(f)` | 排入延迟队列，通过事件循环稍后执行 |
| `Config.now_if_args(f)` | 有命令行文件参数时立即执行，否则延迟 |
| `Config.on_event(event, f)` | 按指定事件触发执行 |
| `Config.on_filetype(ft, f)` | 按指定文件类型条件触发执行 |

因此，读取 `plugin/45_tools.lua` 不代表 Conform 已初始化；其中的 `Config.later(...)` 只在当时排入队列。`after/plugin/` 也不保证晚于这些延迟任务。

`vim.pack.add()` 会使插件可用，并按 `load` 选项决定是否立即执行插件脚本。在本机 0.12.6 中，读取 `init.lua` 期间默认 `load = false`，之后默认 `load = true`。因此，在 `Config.later()` 中添加的插件，其脚本可能晚于启动阶段的 `after/plugin/` 执行。

参考：`:help vim.pack.add()`，以及本地 `init.lua`。

## 6. 编辑缩进与格式化器配置

Neovim 的缩进选项和外部格式化器的规则是两套配置：

| 配置 | 作用 |
|---|---|
| `tabstop` | 文件中 Tab 字符的显示宽度 |
| `shiftwidth` | 自动缩进、`>>` / `<<` 等操作的缩进宽度；为 0 时使用 `tabstop` |
| `softtabstop` | 插入模式中 Tab / 退格的软制表行为；为 0 时禁用软制表位 |
| `expandtab` | 输入缩进时使用空格代替 Tab，不会自动转换已有文本 |
| `biome.json` / `biome.jsonc` | Biome 的项目格式化规则 |
| `.stylua.toml` | StyLua 的项目格式化规则 |
| `.editorconfig` | 编辑器可读取的项目级格式、缩进选项；是否被格式化器读取取决于工具及其配置 |

当前配置中，JS/TS/JSON 系列的编辑默认值与 Biome 默认值一致：Tab 缩进，宽度 2。Conform 的 Biome 参数也已覆盖，使其不再根据缓冲区选项改变格式化参数：没有项目配置时使用 Biome 默认值，有配置时遵循项目规则。

`biome.json` 本身不会自动修改 Neovim 的 `tabstop` 或 `expandtab`。若项目使用不同风格，可以用 `.editorconfig` 同步编辑器选项。

## 7. 查看实际加载顺序与最终设置

在 Neovim 内执行：

```vim
" 查看已加载脚本及其记录顺序
:scriptnames

" 查看当前 runtimepath 和完整运行时路径
:set runtimepath?
:lua vim.print(vim.api.nvim_list_runtime_paths())

" 查看可搜索到的 JavaScript Lua ftplugin（包含 after 路径）
:lua vim.print(vim.api.nvim_get_runtime_file("ftplugin/javascript.lua", true))

" 查看当前文件类型和实际缩进值，以及最后设置来源
:setlocal filetype?
:verbose setlocal tabstop? shiftwidth? softtabstop? expandtab?

" 查看 FileType 自动命令及其定义来源
:verbose autocmd FileType

" 查看当前启用的 LSP 和格式化器
:checkhealth vim.lsp
:ConformInfo
```

在 shell 中记录一次正常打开文件的启动耗时：

```sh
nvim --startuptime /tmp/nvim-startup.log example.js
```

`:scriptnames` 和启动日志帮助追踪脚本加载，但不代表所有异步任务的完成顺序。排查覆盖问题时，结合最终选项值、自动命令来源和插件自身的诊断信息判断。


## 8. LSP 与格式化工具的统一声明

`lua/tools.lua` 返回 `{ lsp = {}, format = {} }`，由 `plugin/45_tools.lua` 统一读取：

- `lsp.<server>.mason` 指定 Mason 包名，服务端的启动参数、根目录和设置仍放在 `lsp/<server>.lua`。
- `format.tools.<formatter>.mason` 指定 Mason 包名，`config` 是可选的 Conform formatter 配置。
- `format.by_ft` 对应 Conform 的 `formatters_by_ft`，列表顺序决定格式化顺序，也支持 Conform 的候选工具选项。
- `mason = false` 表示工具由系统或项目管理，不参与 Mason 安装；LSP 启用和 Conform 配置仍然生效。

LSP 名、Conform formatter 名和 Mason 包名分别显式配置，例如 `lua_ls` 对应 `lua-language-server`，`ruff_format` 对应 `ruff`。

启动时先初始化 Mason 和 Conform，再异步刷新 registry，将两类工具的 Mason 包名去重后安装。已安装或正在安装的包会跳过。命令已可执行的 LSP 可立即启用，安装成功后会再次检查并启用服务端。缺失包、刷新失败和安装失败会显示提示，安装日志可通过 `:MasonLog` 查看。

保存格式化保持 500 ms 超时，专用格式化器不可用时回退到 LSP。首次安装完成前可能暂时使用回退；格式化工具安装完成后，后续格式化会自动检测到它，无需重新初始化 Conform。
