{ pkgs, global_settings, ... }:

let
  rcloneMountHelper = pkgs.runCommand "mount-rclone-helper" { } ''
    mkdir -p $out/sbin
    ln -s ${pkgs.rclone}/bin/rclone $out/sbin/mount.rclone
  '';
in
{
  services.autofs = {
    enable = true;
    autoMaster =
      let
        # ExFAT -fstype=exfat,uid=1000,gid=1000,umask=022,dmask=022,fmask=133 :/dev/disk/by-label/NTFS128G
        # sudo ntfsfix /dev/disk/by-label/NTFS128G
        mapConf = pkgs.writeText "autofs.mnt" ''

          NVME_NTFS  -fstype=ntfs3,force,uid=1000,gid=1000,umask=022,dmask=022,fmask=133 :/dev/disk/by-label/NTFS
          DATA128G  -fstype=ntfs3,force,uid=1000,gid=1000,umask=022,dmask=022,fmask=133 :/dev/disk/by-label/NTFS128G
          HDD25  -fstype=exfat,uid=1000,gid=1000,umask=022,dmask=022,fmask=133 :/dev/disk/by-label/HDD25
          SMB_NAS   -fstype=cifs,credentials=/etc/nixos/,uid=1000,gid=1000,iocharset=utf8,vers=3.0 ://192.168.1.101/ShareName
          ROUTER  -fstype=fuse.sshfs,allow_other,default_permissions,uid=1000,gid=1000,umask=022,IdentityFile=/etc/ssh-autofs/router_key,StrictHostKeyChecking=accept-new,UserKnownHostsFile=/etc/ssh-autofs/known_hosts,reconnect,ServerAliveInterval=15,ServerAliveCountMax=3 :sshfs\#root@192.168.1.1:/
          TG_S3  -fstype=rclone,config=/etc/rclone-autofs/rclone.conf,allow-other,allow-non-empty,uid=1000,gid=100,umask=022,vfs-cache-mode=writes,vfs-write-back=0s,cache-dir=/var/cache/rclone-tg-s3,dir-cache-time=30s,poll-interval=0 :tg_s3:tg
        '';
      in
      ''
        /mnt ${mapConf} --timeout 35
      '';
  };

  system.fsPackages = [ rcloneMountHelper ];

  environment.systemPackages = [
    pkgs.sshfs
    pkgs.rclone
  ];

  system.activationScripts.routerAutofsKey = ''
    if [ -f /home/nixos/.ssh/id_ed25519 ]; then
      ${pkgs.coreutils}/bin/install -d -m 700 /etc/ssh-autofs
      ${pkgs.coreutils}/bin/install -m 600 /home/nixos/.ssh/id_ed25519 /etc/ssh-autofs/router_key
      if [ -f /home/nixos/.ssh/known_hosts ]; then
        ${pkgs.coreutils}/bin/install -m 644 /home/nixos/.ssh/known_hosts /etc/ssh-autofs/known_hosts
      fi
    fi
  '';

  system.activationScripts.rcloneAutofsConfig = ''
    if [ -f ${global_settings.secretsDir}/rclone.conf ]; then
      ${pkgs.coreutils}/bin/install -d -m 700 /etc/rclone-autofs /var/cache/rclone-tg-s3
      ${pkgs.coreutils}/bin/install -m 600 ${global_settings.secretsDir}/rclone.conf /etc/rclone-autofs/rclone.conf
    fi
  '';
}
