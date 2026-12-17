{
  pkgs,
  username,
  inputs,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = [
      inputs.wechat-devtools.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    home-manager.users.${username} = homeConfig;
  }
