{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = [ pkgs.photocraft ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager.users.${username} = homeConfig;
  }
