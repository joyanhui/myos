{ pkgs, global_settings, ... }:

let
  s3fsMountHelper = pkgs.runCommand "mount-s3fs-helper" { } ''
    mkdir -p $out/bin $out/sbin
    cat > $out/sbin/mount.s3fs <<'EOF'
    #!/bin/sh
    for arg do
      shift
      [ "$arg" = "-n" ] || set -- "$@" "$arg"
    done
    exec ${pkgs.s3fs}/bin/s3fs "$@"
    EOF
    cat > $out/sbin/mount.fuse.sshfs <<'EOF'
    #!/bin/sh
    for arg do
      shift
      case "$arg" in
        -n) ;;
        sshfs#*) set -- "$@" "''${arg#sshfs#}" ;;
        *) set -- "$@" "$arg" ;;
      esac
    done
    exec ${pkgs.sshfs}/bin/sshfs "$@"
    EOF
    chmod +x $out/sbin/mount.s3fs $out/sbin/mount.fuse.sshfs
    ln -s $out/sbin/mount.s3fs $out/bin/mount.s3fs
    ln -s $out/sbin/mount.fuse.sshfs $out/bin/mount.fuse.sshfs
    ln -s ${pkgs.s3fs}/bin/s3fs $out/bin/s3fs
    ln -s ${pkgs.sshfs}/bin/sshfs $out/bin/sshfs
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
          sda2  -fstype=ntfs3,force,uid=1000,gid=100,umask=022,dmask=022,fmask=022 :/dev/disk/by-label/DATA
          HDD25  -fstype=exfat,uid=1000,gid=1000,umask=022,dmask=022,fmask=133 :/dev/disk/by-label/HDD25
          SMB_NAS   -fstype=cifs,credentials=/etc/nixos/,uid=1000,gid=1000,iocharset=utf8,vers=3.0 ://192.168.1.101/ShareName
          ROUTER  -fstype=fuse.sshfs,allow_other,default_permissions,uid=1000,gid=1000,umask=022,IdentityFile=/etc/ssh-autofs/router_key,StrictHostKeyChecking=accept-new,UserKnownHostsFile=/etc/ssh-autofs/known_hosts,reconnect,ServerAliveInterval=15,ServerAliveCountMax=3 :sshfs\#root@192.168.1.1:/
          TG_S3  -fstype=s3fs,passwd_file=/etc/s3fs-autofs/passwd-tg-s3,url=https://cf-aio.leiyanhui.com,endpoint=auto,use_path_request_style,allow_other,uid=1000,gid=100,umask=022,nomultipart,nocopyapi,listobjectsv2,use_cache=/var/cache/s3fs-tg-s3,ensure_diskfree=1024,stat_cache_expire=900,retries=3,connect_timeout=10,readwrite_timeout=60 :tg-s3
        '';
      in
      ''
        /mnt ${mapConf} --timeout 35
      '';
  };

  system.fsPackages = [ s3fsMountHelper ];

  systemd.services.autofs.path = [
    s3fsMountHelper
    pkgs.sshfs
    pkgs.fuse3
  ];

  environment.systemPackages = [
    s3fsMountHelper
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

  system.activationScripts.s3fsAutofsConfig = ''
    if [ -f ${global_settings.secretsDir}/tg_s3_passwd_s3fs ]; then
      ${pkgs.coreutils}/bin/install -d -m 700 /etc/s3fs-autofs /var/cache/s3fs-tg-s3
      ${pkgs.coreutils}/bin/install -m 600 ${global_settings.secretsDir}/tg_s3_passwd_s3fs /etc/s3fs-autofs/passwd-tg-s3
    fi
  '';
}
