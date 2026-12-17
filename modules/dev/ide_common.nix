{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = with pkgs; [
      prettier
      universal-ctags
      delta
      gitlint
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
