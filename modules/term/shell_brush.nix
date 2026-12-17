{ pkgs, lib, username, ... }:
let
  inherit (import ./shell_common_aliases.nix) commonAliases;
in
{
  home-manager.users.${username} = {
    home.packages = [ pkgs.brush ];

    home.file.".brushrc".text = lib.concatLines (
      lib.mapAttrsToList (name: value: "alias ${lib.escapeShellArg "${name}=${value}"}") commonAliases
    );

    xdg.configFile."brush/config.toml".text = ''
      [ui]
      syntax-highlighting = true
    '';
  };
}
