{ pkgs
, username
, hmStandalone ? false
, ...
}:
let
  homeConfig = {
    home.packages = with pkgs; [
      chromium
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
