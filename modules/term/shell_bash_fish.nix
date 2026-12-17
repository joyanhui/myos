{
  username,
  lib,
  global_settings,
  ...
}:
let
  inherit (import ./shell_common_aliases.nix { inherit global_settings lib; }) commonAliases;
in
{
  home-manager.users.${username}.programs = {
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
}
