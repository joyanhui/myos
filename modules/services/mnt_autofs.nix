{ pkgs, ... }:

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
        '';
      in
      ''
        /mnt ${mapConf} --timeout 35
      '';
  };

  environment.systemPackages = [ pkgs.sshfs ];

  system.activationScripts.routerAutofsKey = ''
    if [ -f /home/nixos/.ssh/id_ed25519 ]; then
      ${pkgs.coreutils}/bin/install -d -m 700 /etc/ssh-autofs
      ${pkgs.coreutils}/bin/install -m 600 /home/nixos/.ssh/id_ed25519 /etc/ssh-autofs/router_key
      if [ -f /home/nixos/.ssh/known_hosts ]; then
        ${pkgs.coreutils}/bin/install -m 644 /home/nixos/.ssh/known_hosts /etc/ssh-autofs/known_hosts
      fi
    fi
  '';

}
