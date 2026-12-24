{
  pkgs,
  username,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = {
      programs.brave = {
        enable = true;
        package = pkgs.brave-origin;
        extensions = import ./brave_extensions.nix;
        commandLineArgs = [
          #       "--password-store=gnome-libsecret"
          #      "--enable-accelerated-video-decode"
          #     "--disable-features=WaylandWpColorManagerV1"
          # "--ozone-platform=wayland"
          "--password-store=basic"
        ];

      };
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
