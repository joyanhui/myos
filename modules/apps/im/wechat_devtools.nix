{
  pkgs,
  username,
  inputs,
  ...
}:
{
  home-manager.users.${username} = {
    home.packages = [
      inputs.wechat-devtools.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
