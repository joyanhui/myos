{
  config,
  pkgs,
  username,
  global_settings,
  hmStandalone ? false,
  ...
}:
let
  homeConfig = { config, ... }: {
        home.packages = with pkgs; [
          rclone
          sshfs-fuse
          fuse3
          fuse
          kopia
          rclone-browser
        ];
        xdg.configFile."rclone/rclone.conf".source =
          config.lib.file.mkOutOfStoreSymlink "${global_settings.secretsDir}/rclone.conf";
      };
in
if hmStandalone then
  homeConfig { inherit config; }
else
  {
    home-manager = {
      users.${username} = homeConfig;
    };
  }
