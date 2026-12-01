{
  pkgs,
  username,
  ...
}:
let
  sharedKeys = {
    prefix = {
      tmux = "C-b";
      zellij = "Ctrl b";
    };
    splitHorizontal = {
      tmux = "%";
      zellij = "%";
    };
    splitVertical = {
      tmux = "\"";
      zellij = "\\\"";
    };
    newTab = {
      tmux = "c";
      zellij = "c";
    };
    nextTab = {
      tmux = "n";
      zellij = "n";
    };
    previousTab = {
      tmux = "p";
      zellij = "p";
    };
    renameTab = {
      tmux = ",";
      zellij = ",";
    };
    closePane = {
      tmux = "x";
      zellij = "x";
    };
    closeTab = {
      tmux = "&";
      zellij = "&";
    };
    fullscreen = {
      tmux = "z";
      zellij = "z";
    };
    focusLeft = {
      tmux = "h";
      zellij = "h";
    };
    focusDown = {
      tmux = "j";
      zellij = "j";
    };
    focusUp = {
      tmux = "k";
      zellij = "k";
    };
    focusRight = {
      tmux = "l";
      zellij = "l";
    };
    nextPane = {
      tmux = "o";
      zellij = "o";
    };
    detach = {
      tmux = "d";
      zellij = "d";
    };
    nextLayout = {
      tmux = "Space";
      zellij = "Space";
    };
    enterScroll = {
      tmux = "[";
      zellij = "[";
    };
    scrollDown = {
      tmux = "j";
      zellij = "j";
    };
    scrollUp = {
      tmux = "k";
      zellij = "k";
    };
    halfPageDown = {
      tmux = "d";
      zellij = "d";
    };
    halfPageUp = {
      tmux = "u";
      zellij = "u";
    };
    pageDown = {
      tmux = "C-f";
      zellij = "Ctrl f";
    };
    pageUp = {
      tmux = "C-b";
      zellij = "Ctrl b";
    };
    exitScroll = {
      tmux = "q";
      zellij = "q";
    };
  };

  tmuxConfig = ''
    set -g extended-keys on
    set -g extended-keys-format csi-u
    set -g set-clipboard on
    set -as terminal-features ',*:clipboard'
    set -g mode-keys vi

    bind-key ${sharedKeys.splitHorizontal.tmux} split-window -h
    bind-key '${sharedKeys.splitVertical.tmux}' split-window -v
    bind-key ${sharedKeys.newTab.tmux} new-window
    bind-key ${sharedKeys.nextTab.tmux} next-window
    bind-key ${sharedKeys.previousTab.tmux} previous-window
    bind-key ${sharedKeys.renameTab.tmux} command-prompt -I "#W" "rename-window '%%'"
    bind-key ${sharedKeys.closePane.tmux} confirm-before -p "kill-pane #P? (y/n)" kill-pane
    bind-key ${sharedKeys.closeTab.tmux} confirm-before -p "kill-window #W? (y/n)" kill-window
    bind-key ${sharedKeys.fullscreen.tmux} resize-pane -Z
    bind-key ${sharedKeys.focusLeft.tmux} select-pane -L
    bind-key ${sharedKeys.focusDown.tmux} select-pane -D
    bind-key ${sharedKeys.focusUp.tmux} select-pane -U
    bind-key ${sharedKeys.focusRight.tmux} select-pane -R
    bind-key ${sharedKeys.nextPane.tmux} select-pane -t :.+
    bind-key ${sharedKeys.detach.tmux} detach-client
    bind-key ${sharedKeys.nextLayout.tmux} next-layout
    bind-key ${sharedKeys.enterScroll.tmux} copy-mode
    bind-key -T copy-mode-vi ${sharedKeys.scrollDown.tmux} send-keys -X scroll-down
    bind-key -T copy-mode-vi ${sharedKeys.scrollUp.tmux} send-keys -X scroll-up
    bind-key -T copy-mode-vi ${sharedKeys.halfPageDown.tmux} send-keys -X halfpage-down
    bind-key -T copy-mode-vi ${sharedKeys.halfPageUp.tmux} send-keys -X halfpage-up
    bind-key -T copy-mode-vi ${sharedKeys.pageDown.tmux} send-keys -X page-down
    bind-key -T copy-mode-vi ${sharedKeys.pageUp.tmux} send-keys -X page-up
    bind-key -T copy-mode-vi Escape send-keys -X cancel
    bind-key -T copy-mode-vi ${sharedKeys.exitScroll.tmux} send-keys -X cancel
    bind-key P display-popup -w 80% -h 80% -E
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
            bind "${sharedKeys.prefix.zellij}" { SwitchToMode "Tmux"; }
        }
        tmux {
            bind "${sharedKeys.prefix.zellij}" { Write 2; SwitchToMode "Normal"; }
            bind "${sharedKeys.splitVertical.zellij}" { NewPane "Down"; SwitchToMode "Normal"; }
            bind "${sharedKeys.splitHorizontal.zellij}" { NewPane "Right"; SwitchToMode "Normal"; }
            bind "${sharedKeys.fullscreen.zellij}" { ToggleFocusFullscreen; SwitchToMode "Normal"; }
            bind "${sharedKeys.newTab.zellij}" { NewTab; SwitchToMode "Normal"; }
            bind "${sharedKeys.renameTab.zellij}" { SwitchToMode "RenameTab"; }
            bind "${sharedKeys.previousTab.zellij}" { GoToPreviousTab; SwitchToMode "Normal"; }
            bind "${sharedKeys.nextTab.zellij}" { GoToNextTab; SwitchToMode "Normal"; }
            bind "Left" "${sharedKeys.focusLeft.zellij}" { MoveFocus "Left"; SwitchToMode "Normal"; }
            bind "Down" "${sharedKeys.focusDown.zellij}" { MoveFocus "Down"; SwitchToMode "Normal"; }
            bind "Up" "${sharedKeys.focusUp.zellij}" { MoveFocus "Up"; SwitchToMode "Normal"; }
            bind "Right" "${sharedKeys.focusRight.zellij}" { MoveFocus "Right"; SwitchToMode "Normal"; }
            bind "${sharedKeys.nextPane.zellij}" { FocusNextPane; }
            bind "${sharedKeys.detach.zellij}" { Detach; }
            bind "${sharedKeys.nextLayout.zellij}" { NextSwapLayout; }
            bind "${sharedKeys.closePane.zellij}" { CloseFocus; SwitchToMode "Normal"; }
            bind "${sharedKeys.closeTab.zellij}" { CloseTab; SwitchToMode "Normal"; }
            bind "${sharedKeys.enterScroll.zellij}" { SwitchToMode "Scroll"; }
        }
        scroll {
            bind "Esc" "${sharedKeys.exitScroll.zellij}" { ScrollToBottom; SwitchToMode "Normal"; }
            bind "${sharedKeys.scrollDown.zellij}" "Down" { ScrollDown; }
            bind "${sharedKeys.scrollUp.zellij}" "Up" { ScrollUp; }
            bind "${sharedKeys.pageDown.zellij}" "PageDown" { PageScrollDown; }
            bind "${sharedKeys.pageUp.zellij}" "PageUp" { PageScrollUp; }
            bind "${sharedKeys.halfPageDown.zellij}" { HalfPageScrollDown; }
            bind "${sharedKeys.halfPageUp.zellij}" { HalfPageScrollUp; }
        }
        renametab {
            bind "Enter" { SwitchToMode "Normal"; }
            bind "Esc" { UndoRenameTab; SwitchToMode "Tmux"; }
        }
    }
  '';

  tmuxHelp = pkgs.writeShellScriptBin "tmux-help" ''
    cat <<'EOF'
    tmux 快捷键

    前缀键：Ctrl+B（先按前缀，再按后续按键）

    分屏：% 左右分屏，" 上下分屏，h/j/k/l 或方向键切换焦点，o 下一个分屏，x 关闭分屏，z 全屏切换
    标签：c 新建，n 下一个，p 上一个，, 重命名，& 关闭
    会话：d 断开并保留后台会话
    布局：Space 切换布局
    回滚：[ 进入回滚模式；j/k 滚动，d/u 半页滚动，Ctrl+F/Ctrl+B 翻页，Esc/q 返回
    浮动命令窗口：P

    会话管理命令
    查看所有后台会话：tmux ls
    重新进入后台会话：tmux attach 或 tmux a
    重新进入指定会话：tmux attach -t <会话名>
    创建并进入新会话：tmux new -s <会话名>
    直接后台创建会话：tmux new -d -s <会话名>
    直接后台创建会话并运行命令：tmux new -d -s <会话名> '<命令>'
    创建或进入会话：tmux new -A -s <会话名>
    在指定会话中运行命令：tmux send-keys -t <会话名> '<命令>' Enter
    切换到指定会话：tmux switch-client -t <会话名>
    关闭指定会话：tmux kill-session -t <会话名>
    EOF
  '';

  zellijHelp = pkgs.writeShellScriptBin "zellij-help" ''
    cat <<'EOF'
    Zellij tmux 模式快捷键

    前缀键：Ctrl+B（先按前缀，再按后续按键）

    分屏：% 左右分屏，" 上下分屏，方向键或 h/j/k/l 切换焦点，o 下一个分屏，x 关闭分屏，z 全屏切换
    标签：c 新建，n 下一个，p 上一个，, 重命名，& 关闭
    会话：d 断开并保留后台会话
    布局：Space 切换布局
    回滚：[ 进入回滚模式；方向键或 j/k 滚动，d/u 半页滚动，Ctrl+F/Ctrl+B 翻页，Esc/q 返回
    前缀：Ctrl+B 再按 Ctrl+B，向当前程序发送 Ctrl+B

    会话管理命令
    查看所有会话：zellij list-sessions（简写 zellij ls）
    进入会话（没有就创建）：zellij attach -c <会话名>
    进入已有会话（无同名则报错）：zellij attach <会话名>
    后台创建会话：zellij attach -b <会话名>
    新开一个命名会话：zellij -s <会话名>
    在会话内新开分屏运行命令：zellij run -- <命令>
    在当前分屏内运行命令：zellij run --in-place -- <命令>
    立即关闭指定会话：zellij kill-session <会话名>
    关闭全部会话：zellij kill-all-sessions
    删除已复活的会话记录：zellij delete-session <会话名>
    删除全部会话记录：zellij delete-all-sessions
    EOF
  '';
in
{
  home-manager.users.${username} =
    { ... }:
    {
      home.packages = [
        pkgs.unstable.zellij
        tmuxHelp
        zellijHelp
      ];

      programs.tmux = {
        enable = true;
        mouse = true;
        prefix = sharedKeys.prefix.tmux;
        extraConfig = tmuxConfig;
      };

      xdg.configFile."zellij/config.kdl".text = zellijConfig;
    };
}
