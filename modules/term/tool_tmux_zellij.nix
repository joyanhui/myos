{
  pkgs,
  lib,
  username,
  hmStandalone ? false,
  moduleTags ? [ ],
  ...
}:
let
  isDarwin = lib.elem "darwin" moduleTags;
  tmuxConfig = ''
    set -g extended-keys on
    set -g allow-passthrough on
    set -g visual-activity off
    set -g focus-events on
    set -g extended-keys-format csi-u
    set -g set-clipboard on
    set -as terminal-features ',*:clipboard'
    set -g mode-keys vi
    bind-key u display-popup -w 80% -h 80% -E -s 'fg=terminal,bg=terminal' -S 'fg=themelightgrey,bg=terminal'
  '';

  zellijConfig = ''
    mouse_mode true
    copy_clipboard "system"
    copy_on_select true
    support_kitty_keyboard_protocol true
    scroll_mode_sync true
    show_startup_tips false
    show_release_notes false
    default_mode "normal"

    keybinds clear-defaults=true {
        normal {
            bind "Ctrl b" { SwitchToMode "Tmux"; }
        }
        tmux {
            bind "Ctrl b" { Write 2; SwitchToMode "Normal"; }
            bind "\"" { NewPane "Down"; SwitchToMode "Normal"; }
            bind "%" { NewPane "Right"; SwitchToMode "Normal"; }
            bind "u" { NewFloatingPane; SwitchToMode "Normal"; }
            bind "z" { ToggleFocusFullscreen; SwitchToMode "Normal"; }
            bind "c" { NewTab; SwitchToMode "Normal"; }
            bind "," { SwitchToMode "RenameTab"; }
            bind "p" { GoToPreviousTab; SwitchToMode "Normal"; }
            bind "n" { GoToNextTab; SwitchToMode "Normal"; }
            bind "Left" "h" { MoveFocus "Left"; SwitchToMode "Normal"; }
            bind "Down" "j" { MoveFocus "Down"; SwitchToMode "Normal"; }
            bind "Up" "k" { MoveFocus "Up"; SwitchToMode "Normal"; }
            bind "Right" "l" { MoveFocus "Right"; SwitchToMode "Normal"; }
            bind "o" { FocusNextPane; }
            bind "d" { Detach; }
            bind "Space" { NextSwapLayout; }
            bind "x" { CloseFocus; SwitchToMode "Normal"; }
            bind "&" { CloseTab; SwitchToMode "Normal"; }
            bind "[" { SwitchToMode "Scroll"; }
        }
        scroll {
            bind "Esc" "q" { ScrollToBottom; SwitchToMode "Normal"; }
            bind "j" "Down" { ScrollDown; }
            bind "k" "Up" { ScrollUp; }
            bind "Ctrl f" "PageDown" { PageScrollDown; }
            bind "Ctrl b" "PageUp" { PageScrollUp; }
            bind "d" { HalfPageScrollDown; }
            bind "u" { HalfPageScrollUp; }
        }
        renametab {
            bind "Enter" { SwitchToMode "Normal"; }
            bind "Esc" { UndoRenameTab; SwitchToMode "Tmux"; }
        }
        locked {
            bind "Ctrl g" { SwitchToMode "Normal"; }
        }
        shared_except "locked" {
            bind "Ctrl g" { SwitchToMode "Locked"; }
            bind "Alt f" { ToggleFloatingPanes; }
        }
    }
  '';

  multiplexerHelp = ''
    cat <<'EOF'
    tmux / Zellij 快捷键

    前缀：tmux Ctrl+B；Zellij Ctrl+B（进入 Tmux 模式）
    锁定/解锁：Zellij Ctrl+G
    分屏：左右 tmux % / Zellij %；上下 tmux " / Zellij "；焦点 tmux 方向键 / Zellij h/j/k/l 或方向键；下一个 tmux o / Zellij o；关闭 tmux x / Zellij x；全屏 tmux z / Zellij z
    标签：新建 c；下一个 n；上一个 p；重命名 ,；关闭 &
    会话：断开并保留后台会话 d
    布局：Space 切换
    回滚：[ 进入；方向键或 j/k 滚动；d/u 半页滚动；Ctrl+F/Ctrl+B 翻页；Esc/q 返回
    发送 Ctrl+B：tmux Ctrl+B 后再按 Ctrl+B；Zellij Ctrl+B 后再按 Ctrl+B
    tmux 和 Zellij 均可按 Ctrl+B 后再按小写 u 打开浮动终端

    会话管理命令
    列出会话：tmux ls；zellij ls
    进入会话：tmux attach 或 tmux a；按名称进入 tmux attach -t <会话名>；Zellij attach -c <会话名>（没有则创建）/ attach <会话名>（没有则报错）
    新建并进入命名会话：tmux new -s <会话名>；Zellij -s <会话名>
    后台创建会话：tmux new -d -s <会话名>；Zellij attach -b <会话名>
    后台创建并运行命令：tmux new -d -s <会话名> '<命令>'
    创建或进入会话：tmux new -A -s <会话名>
    在指定会话中运行命令：tmux send-keys -t <会话名> '<命令>' Enter
    切换到指定会话：tmux switch-client -t <会话名>
    关闭指定会话：tmux kill-session -t <会话名>；Zellij kill-session <会话名>
    关闭全部 Zellij 会话：zellij kill-all-sessions
    删除已复活的 Zellij 会话记录：zellij delete-session <会话名>
    删除全部 Zellij 会话记录：zellij delete-all-sessions
    EOF
  '';

  tmuxHelp = pkgs.writeShellScriptBin "tmux-help" multiplexerHelp;
  zellijHelp = pkgs.writeShellScriptBin "zellij-help" multiplexerHelp;
  homeConfig = {
    home.packages = [ tmuxHelp ] ++ lib.optionals (!isDarwin) [
      pkgs.unstable.zellij
      zellijHelp
    ];

    programs.tmux = {
      enable = true;
      mouse = true;
      extraConfig = tmuxConfig;
    };

    xdg.configFile."zellij/config.kdl".text = zellijConfig;
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager.users.${username} = homeConfig;
  }
