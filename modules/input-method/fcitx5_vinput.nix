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
  };
in
{
  i18n.inputMethod.fcitx5.addons = [ vinput ];
}
// (if hmStandalone then homeConfig else { home-manager.users.${username} = homeConfig; })
