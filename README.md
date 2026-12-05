# dotfiles

使用 chezmoi 管理 dotfiles。配置源为本仓库，目标为用户主目录。

## 同步约定

- **写前确认方向和范围。** 仅检查时不写入。收回（本机 → 源）或应用（源 → 本机）前，核对目标路径与源路径，预览差异；两侧都有独立改动时先备份并合并。检查自动暂存、提交、推送及钩子，确保附带动作在本次授权内。
- **按条目类型处理。** 已受管的普通文件可用 `re-add` 收回；模板需合入源模板并保留条件与变量。外部条目、符号链接和目录权限分别核对，不能仅凭退出码认定已同步。
- **按目标验收。** 收回后用 `chezmoi cat` 对照本地内容，合并时确认两侧改动均保留；应用后核对目标内容和权限。需确认程序已加载配置时，另行验证运行行为。

## chezmoi 常用命令

- `chezmoi init <git-url>`：初始化仓库；已有仓库时填入地址会拉取远端。
- `chezmoi cd`：进入源目录。
- `chezmoi add <文件或目录>`：加入源状态。
- `chezmoi status` / `chezmoi diff`：查看源与目标的差异。
- `chezmoi apply`：把源状态应用到本机。
- `chezmoi re-add <文件>`：把本机改动收回源（普通文件）。

## 前置依赖

- chezmoi、age、git；源目录同时使用 jj。
- zsh 与 fish：配置中同时保留两套 shell 配置。

## 软件清单

`packages.txt` 从当前系统导出，供换机参考，不是必须全部安装的依赖。更新与恢复：

```bash
paru -Qqe > packages.txt
paru -S --needed - < packages.txt
```
