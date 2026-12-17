{ config
, lib
, pkgs
, username
, hmStandalone ? false
, ...
}:
let
  dataDir = "${config.users.users.${username}.home}/.local/share/silverbullet";
  homeConfig = {
    home.packages = with pkgs; [
      silverbullet
    ];
  };
in
if hmStandalone then
  homeConfig
else
  {
    systemd.services.silverbullet = {
      description = "SilverBullet";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        User = username;
        WorkingDirectory = config.users.users.${username}.home;
        ExecStartPre = ''${lib.getExe' pkgs.coreutils "mkdir"} -p "${dataDir}"'';
        ExecStart = ''${lib.getExe pkgs.silverbullet} --hostname 0.0.0.0 --port 3000 "${dataDir}"'';
        Restart = "on-failure";
        UMask = "0077";
      };
    };

    home-manager = {
      users.${username} = homeConfig;
    };
  }
