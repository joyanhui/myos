{
  pkgs,
  username,
  config,
  lib,
  global_settings,
  ...
}:
let
  inherit (import ./shell_common_aliases.nix { inherit global_settings lib; }) commonAliases;
in
{
  programs.bash = {
    completion.enable = true;
    shellAliases = commonAliases // {};
  };

  home-manager = {
    users.${username} =
      { config, lib, ... }:
      {
        home.packages = with pkgs; [
          bash
        ];
        programs.bash = {
          enable = true;
          enableCompletion = true;
          historySize = 10000;
          historyFileSize = 10000;
        };
      };
  };

}
