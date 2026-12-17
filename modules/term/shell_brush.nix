{
  config,
  pkgs,
  lib,
  global_settings,
  username,
  hmStandalone ? false,
  ...
}:
let
  inherit (import ./shell_common_aliases.nix { inherit global_settings lib; }) commonAliases;
  homeConfig = { config, ... }: {
    home.packages = [ pkgs.brush pkgs.starship ];

    programs.bash.profileExtra = lib.mkAfter ''
      case $- in
        *i*)
          if [ -n "''${BRUSH_VERSION:-}" ] && [ -r "$HOME/.brushrc" ] && shopt -q login_shell; then
            . "$HOME/.brushrc"
          fi
          ;;
      esac
    '';

    home.file.".brushrc".text = ''
      ${lib.concatLines (
        lib.mapAttrsToList (name: value: "alias ${lib.escapeShellArg "${name}=${value}"}") commonAliases
      )}
      if [[ -t 1 && $TERM != dumb && -z ''${NO_COLOR:-} ]]; then
        alias ls='ls --color=auto'
        alias grep='grep --color=auto'
        alias diff='diff --color=auto'
        alias ip='ip -color=auto'
        if [[ $(command lsblk --help 2>/dev/null) == *--highlight* ]]; then
          alias ${lib.escapeShellArg "lsblk=${commonAliases.lsblk} --highlight 'TYPE == \"disk\"'"}
        fi
      fi
      PS1='\[\e[6 q\]\u@\h $PWD\n> '
      if [[ $TERM != dumb ]]; then
        export STARSHIP_CONFIG="''${XDG_CONFIG_HOME:-$HOME/.config}/brush/starship.toml"
        starship_set_cursor() { printf '\033[6 q'; }
        starship_precmd_user_func=starship_set_cursor
        eval "$(${lib.getExe pkgs.starship} init bash --print-full-init)"
      fi
    '';

    xdg.configFile."brush/starship.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${global_settings.repoDir}/dotfiles/starship_brush.toml";

    xdg.configFile."brush/config.toml".text = ''
      [ui]
      syntax-highlighting = true
    '';
  };
in
if hmStandalone then
  homeConfig { inherit config; }
else
  {
    home-manager.users.${username} = homeConfig;
  }
