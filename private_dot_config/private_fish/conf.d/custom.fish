function paru_update -d "Select AUR packages to upgrade"
    set -l upgrades (command paru -Qauq)
    or return $status
    set -q upgrades[1]; or return 0

    set -l selected (printf '%s\n' $upgrades | command fzf --multi)
    set -l selection_status $status
    switch $selection_status
        case 0
            set -q selected[1]; or return 0
            command paru -Sa -- $selected
        case 1 130
            return 0
        case '*'
            return $selection_status
    end
end

function paru_clean -d "Remove unused dependencies and clean package caches"
    command paru -cns; or return $status
    command sudo paccache -rk3; or return $status
    command paru -Sca --noconfirm
end

function update_mirrors -d "update arch and archlinuxcn mirrors"
    set -l tmpdir (mktemp -d); or return 1
    set -l repos arch archlinuxcn
    set -l lists mirrorlist archlinuxcn-mirrorlist

    for repo in $repos
        command rate-mirrors --entry-country CN --disable-comments-in-file \
            --disable-untested-fallback --save="$tmpdir/$repo" $repo

        if test $status -ne 0; or not command grep -Eq \
                '^[[:space:]]*Server[[:space:]]*=[[:space:]]*https?://[^[:space:]]+' "$tmpdir/$repo"
            echo "生成 $repo 镜像列表失败，保留原配置。" >&2
            command rm -rf -- "$tmpdir"
            return 1
        end
    end

    sudo -v; or begin
        command rm -rf -- "$tmpdir"
        return 1
    end

    for i in 1 2
        sudo install -o root -g root -m 0644 -b -- \
            "$tmpdir/$repos[$i]" "/etc/pacman.d/$lists[$i]"
        or begin
            echo "写入 $lists[$i] 失败，请检查权限及备份。" >&2
            command rm -rf -- "$tmpdir"
            return 1
        end
    end

    command rm -rf -- "$tmpdir"
    echo "镜像列表已更新，旧文件已备份。"
end

# check last system update
function last_update -d "check system last update"
    rg 'system upgrade' /var/log/pacman.log | tail -n 1
end

function y -d "yazi shell wrapper"
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if read -z cwd < "$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
      builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

function check-gui
    if test (count $argv) -ne 1
        echo "用法：check-gui <程序名>"
        echo "示例：check-gui code"
        echo "      check-gui simple_live_app"
        return 1
    end

    set APP $argv[1]
    set PID (pidof $APP | awk '{print $1}')

    if test -z "$PID"
        echo "❌ 未找到运行中的程序：$APP"
        return 1
    end

    echo "🔍 程序：$APP"
    echo "🆔 PID：$PID"
    echo "----------------------------------------"

    set maps (cat /proc/$PID/maps)

    if echo "$maps" | rg -qi "libflutter_linux_gtk"
        echo "✅ Flutter + GTK3"
    else if echo "$maps" | rg -qi "chrome|ozone|electron|chromium"
        echo "✅ Electron / Chromium"
    else if echo "$maps" | rg -qi "qt.*\.so|PySide6|PyQt"
        echo "✅ Qt（Qt5/Qt6/PySide6/PyQt）"
    else if echo "$maps" | rg -qi "libgtk-3|libgtk-4"
        echo "✅ GTK3/GTK4"
    else if echo "$maps" | rg -qi "kf5|kf6|libKF"
        echo "✅ KDE（基于 Qt）"
    else if echo "$maps" | rg -qi "tauri"
        echo "✅ Tauri"
    else
        echo "⚠️  未知框架"
    end
end
