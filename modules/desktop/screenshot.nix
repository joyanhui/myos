{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
    home.packages = with pkgs; [
      flameshot
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    environment.systemPackages = with pkgs; [
      #grim
      slurp
      #grimblast
      wf-recorder
      cliphist
      ksnip
      swappy
      xdg-desktop-portal-wlr
    ];

    home-manager = {
      users.${username} = homeConfig;
    };
  }
