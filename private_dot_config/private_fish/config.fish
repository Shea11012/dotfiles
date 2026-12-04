# Skip x-cmd's shared completion cache so it cannot override Fish completions.
set -g ___X_CMD_ADVISE_ACTIVATION_ON_NON_POSIX_SHELL 0
test ! -e "$HOME/.x-cmd.root/local/data/fish/rc.fish" || source "$HOME/.x-cmd.root/local/data/fish/rc.fish" # boot up x-cmd.
if not status is-interactive
  return
end

if functions -q x
  # Load x-cmd completions in this Fish session using its built-in x-only mode.
  set -lx ___X_CMD_ADVISE_AUTOLOAD_MODE x
  x advise complete fish code | source

  set -l x_cmd_shortcuts "$HOME/.x-cmd.root/local/cache/shortcut/compile/shortcut.fish"
  if test -r "$x_cmd_shortcuts"
    set -l ___X_CMD_ADVISE_ACTIVATION_ON_NON_POSIX_SHELL 1
    source "$x_cmd_shortcuts"
  end
end

if not functions -q fisher
  echo "install fisher"
  curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher   
end


function is_wsl --description "Check if running in WSL"
  if string match -q -r "microsoft|wsl" < /proc/version
    return 0
  else if set -q WSL_DISTRO_NAME || set -q WSL_INTEROP
    return 0
  end

  return 1
end

if not is_wsl
  # set -gx DOCKER_HOST unix://$XDG_RUNTIME_DIR/docker.sock
  # set -gx BROWSER zen-browser
end

fzf_configure_bindings --git_status= --git_log= --directory= --processes= --variables=

# 配置tool
mise activate fish | source
# devbox global shellenv --init-hook | source
zoxide init fish | source
starship init fish | source
sctl completion fish | source
uv generate-shell-completion fish | source
buf completion fish | source
herdr completion fish | source
# 新版本管理工具
jj util completion fish | source

# go-task
task --completion fish | source

# moonbit
fish_add_path "$HOME/.moon/bin"
