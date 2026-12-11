{
  pkgs,
  username,
  ...
}:
{
  home-manager.users.${username}.home.packages = [
    pkgs.wordcraft
    pkgs.gridcraft
    pkgs.deckcraft
  ];
}
