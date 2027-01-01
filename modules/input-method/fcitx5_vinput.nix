{
  pkgs,
  username,
  inputs,
  hmStandalone ? false,
  ...
}:
let
  vinput = pkgs.unstable.fcitx5-vinput.overrideAttrs (_: {
    version = "3.0.1";
    src = pkgs.fetchurl {
      url = "https://github.com/vinput-universe/vinput/archive/refs/tags/v3.0.1.tar.gz";
      hash = "sha256-945wRGYApjsiRw1Uu0ffXn8Afxeor63sFAJV38CmpqM=";
    };
  });

  homeConfig = {
    systemd.user.packages = [ vinput ];
    systemd.user.sessionVariables.VINPUT_ASR_LIBOPUS_PATH = "${pkgs.libopus}/lib/libopus.so.0";
    xdg.dataFile."dbus-1/services/org.vinput.Daemon.service".source =
      "${vinput}/share/dbus-1/services/org.vinput.Daemon.service";
    xdg.configFile."fcitx5/conf/vinput.conf" = {
      force = true;
      text = ''
        TriggerMode=Both

        [TriggerKey]
        0=Shift+space

        [CommandKeys]
        0=Control_R

        [MenuKey]
        0=F8

        [PagePrevKeys]
        0=Page_Up
        1=KP_Page_Up

        [PageNextKeys]
        0=Next
        1=KP_Next
      '';
    };
  };
in
{
  i18n.inputMethod.fcitx5.addons = [ vinput ];
}
// (if hmStandalone then homeConfig else { home-manager.users.${username} = homeConfig; })
