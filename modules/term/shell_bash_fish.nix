{
  username,
  lib,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  inherit (import ./shell_common_aliases.nix { inherit global_settings lib; }) commonAliases;
  homeConfig = {
    programs = {
      bash = {
        enable = true;
        enableCompletion = true;
        shellAliases = commonAliases;
        historySize = 10000;
        historyFileSize = 10000;
      };

      fish = {
        enable = true;
        shellAliases = commonAliases;
      };
    };
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager.users.${username} = homeConfig;
  }
