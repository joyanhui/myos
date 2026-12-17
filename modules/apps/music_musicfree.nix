{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = with pkgs; [
      musicfree-desktop
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
