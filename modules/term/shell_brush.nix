{
  pkgs,
  lib,
  username,
  ...
}:
let
  inherit (import ./shell_common_aliases.nix) commonAliases;
in
{
  home-manager.users.${username} = {
    home.packages = [ pkgs.brush ];

    home.file.".brushrc".text = ''
      ${lib.concatLines (
        lib.mapAttrsToList (name: value: "alias ${lib.escapeShellArg "${name}=${value}"}") commonAliases
      )}
      PS1='\u@\h $PWD \$ '
      if [[ $TERM != dumb && -z ''${NO_COLOR:-} ]]; then
        PS1='\[\e[32m\]\u\[\e[0m\]@\[\e[36m\]\h \[\e[1;34m\]$PWD\[\e[0m\] \$ '
      fi
      PS1='\[\e[6 q\]'"$PS1"
    '';

    xdg.configFile."brush/config.toml".text = ''
      [ui]
      syntax-highlighting = true
    '';
  };
}
