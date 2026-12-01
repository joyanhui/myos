{
  pkgs,
  username,
  ...
}:
{
  home-manager.users.${username}.home.packages = [
    pkgs.mpv
    pkgs.imv
  ];
}
