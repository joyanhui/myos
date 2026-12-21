{
  pkgs,
  username,
  inputs,
  hmStandalone ? false,
  ...
}:
let
  vinput = inputs.fcitx5-vinput.packages.${pkgs.stdenv.hostPlatform.system}.fcitx5-vinput;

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
