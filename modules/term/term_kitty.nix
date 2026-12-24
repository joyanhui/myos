{
  pkgs,
  lib,
  username,
  global_settings,
  hmStandalone ? false,
  moduleTags ? [ ],
  ...
}:
let
  isDarwin = lib.elem "darwin" moduleTags;
  listenOn = if isDarwin then "unix:/tmp/mykitty.sock" else "unix:@mykitty";
  kittyBin = if isDarwin then "/Applications/kitty.app/Contents/MacOS/kitty" else "${pkgs.kitty}/bin/kitty";
  kittyHelp = pkgs.writeShellScriptBin "kitty-help" ''
    cat <<'EOF'
    Kitty 快捷键（默认及当前配置）

    Ctrl+Shift+Enter  新建分屏（当前布局：左右并排）
    Ctrl+"            上下分屏（Ctrl+Shift+'）
    Ctrl+%            左右分屏（Ctrl+Shift+5）
    Ctrl+Shift+W      关闭当前分屏
    Ctrl+Shift+T      新建标签页
    Ctrl+Tab          切换tab
    Ctrl+Shift+R      进入分屏调整大小模式
    Ctrl+shift+ +/-   放大缩小文字1
    EOF
  '';
  font = global_settings.font;
  backgroundColors = [
    "#1A1025"
    "#0A181A"
    "#101A2B"
    "#2A1414"
    "#122418"
    "#2A2110"
  ];
  kittyConfig = background: ''
    font_family ${font.mono}
    font_size ${toString font.size.term}

    term xterm-256color

    tab_fade 1 1 1
    tab_title_template {fmt.fg.red}{bell_symbol}{activity_symbol}{fmt.fg.tab}{index}:{title}

    modify_font underline_position +3
    modify_font underline_thickness 150%

    allow_remote_control yes
    listen_on ${listenOn}

    background_opacity 0.88
    background ${background}

    cursor_blink_interval 0.5

    map ctrl+shift+apostrophe launch --location=hsplit
    map ctrl+shift+5 launch --location=vsplit

    enabled_layouts splits:split_axis=horizontal
  '';
  kittyConfigFiles = builtins.listToAttrs (
    [
      {
        name = "kitty/kitty.conf";
        value.text = kittyConfig (builtins.elemAt backgroundColors 0);
      }
      {
        name = "kitty/quick-access-terminal.conf";
        value.text = ''
          edge top
          lines 50
          hide_on_focus_loss yes
        '';
      }
    ]
    ++ builtins.genList (index: {
      name = "kitty/kitty_${toString index}.conf";
      value.text = kittyConfig (builtins.elemAt backgroundColors index);
    }) (builtins.length backgroundColors)
  );
  lastConfigIndex = builtins.length backgroundColors - 1;
  kittyRandomBg = pkgs.writeShellScriptBin "kitty-random-bg" ''
    set -eu

    configHome="''${XDG_CONFIG_HOME:-$HOME/.config}"
    configIndex="$(${pkgs.coreutils}/bin/shuf -i 0-${toString lastConfigIndex} -n 1)"
    configFile="$configHome/kitty/kitty_$configIndex.conf"

    if [ ! -r "$configFile" ]; then
      printf '%s\n' "Kitty configuration file not found: $configFile" >&2
      exit 1
    fi

    exec ${kittyBin} --config "$configFile" "$@"
  '';
  homeConfig = {
    home.packages = lib.optionals (!isDarwin) [ pkgs.kitty ] ++ [
      kittyRandomBg
      kittyHelp
    ];

    xdg.configFile = kittyConfigFiles;
  };
in
if hmStandalone then
  homeConfig
else
  lib.optionalAttrs isDarwin {
    homebrew.casks = [ "kitty" ];
    system.activationScripts.postActivation.text = ''
      if [ -d /Applications/kitty.app ]; then
        /usr/bin/xattr -dr com.apple.quarantine /Applications/kitty.app || true
        sudo -u ${username} /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/kitty.app || true
        /usr/bin/mdutil -i on / >/dev/null 2>&1 || true
        sudo -u ${username} /usr/bin/mdimport /Applications/kitty.app || true
      fi
    '';
  }
  // {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
