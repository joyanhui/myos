{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = [
      pkgs.mpv
      pkgs.imv
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager.users.${username} = homeConfig;
  }
