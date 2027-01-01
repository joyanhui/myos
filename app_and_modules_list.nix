{ lib, moduleTags }:
let
  knownTags = [
    "common"
    "ai"
    "desktop"
    "gui"
    "dev"
    "editor"
    "input-method"
    "dailyPC"
    "services"
    "wsl"
    "rawos_amd"
    "rawos_amd_tb14p"
    "x240"
    "amd"
    "intel"
    "standaloneLinux"
    "darwin"
  ];

  unknownTags = lib.subtractLists knownTags moduleTags;
  hasTag = tag: lib.elem tag moduleTags;
  StandaloneLinux = hasTag "standaloneLinux";
in
assert lib.assertMsg (unknownTags == [ ])
  "未知 module tag: ${lib.concatStringsSep ", " unknownTags}（合法: ${lib.concatStringsSep ", " knownTags}）";
{
  inherit StandaloneLinux;

  module =
    {
      pkgs,
      lib,
      global_settings,
      ...
    }:
    let
      importIf = condition: module: lib.optional condition module;
    in
    {
      imports =
        [ ]

        ++ importIf (hasTag "common" || hasTag "standaloneLinux") ./modules/system/env_manager.nix
        ++ importIf (hasTag "desktop") ./modules/system/env_manager_wayland.nix
        ++ importIf (hasTag "wsl") ./modules/system/env_manager_wsl.nix
        ++ importIf (hasTag "common" || hasTag "standaloneLinux") ./modules/system/home_user_config.nix
        ++ importIf (hasTag "common") ./modules/system/networking_firewall_config.nix
        ++ importIf (hasTag "common") ./modules/system/nix_config.nix
        ++ importIf (hasTag "common") ./modules/system/system_defaults.nix
        ++ importIf (hasTag "common") ./modules/system/zram.nix
        ++ importIf (hasTag "wsl") ./modules/system/swap_zram_wsl.nix
        ++ importIf (hasTag "common") ./modules/services/openssh.nix
        ++ importIf (hasTag "common") ./modules/services/cron.nix
        ++ importIf (
          hasTag "common" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/term/shell_bash_fish.nix
        ++ importIf (
          hasTag "common" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/term/shell_brush.nix
        ++ importIf (
          hasTag "common" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/term/tool_tmux_zellij.nix
        ++ importIf (hasTag "common") (import "${global_settings.secretRelDir}/user_credentials.nix")
        ++ importIf (
          hasTag "common" || hasTag "standaloneLinux"
        ) "${global_settings.secretRelDir}/sensitive_env.nix"

        ++ importIf (hasTag "amd" || hasTag "intel") ./modules/services/bluetooth.nix
        ++ importIf (hasTag "desktop" && !hasTag "wsl") ./modules/services/power_profiles_daemon.nix
        ++ importIf (hasTag "amd" || hasTag "intel") ./modules/services/mnt_autofs.nix
        ++ importIf ((hasTag "amd" || hasTag "intel") && hasTag "gui") ./modules/apps/recovery_testdisk.nix
        ++ importIf (hasTag "amd") ./machine/hardware_amd.nix
        ++ importIf (hasTag "rawos_amd_tb14p") ./machine/hardware_tb14p.nix
        ++ importIf (hasTag "intel") ./machine/hardware_intel.nix
        ++ importIf (hasTag "x240") ./machine/hardware_x240.nix
        ++ importIf (hasTag "common") ./modules/apps/fastfetch.nix

        ++ importIf (hasTag "amd") ./modules/services/input_keybord_map.nix

        ++ importIf (hasTag "desktop") ./modules/desktop/swaylock.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_wm_base.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_rofi.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_wm_umbriel.nix
        ++ importIf (hasTag "x240") ./modules/desktop/wayvnc_headless.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/remote_touchpad.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_copyq.nix
        # ++ importIf (hasTag "desktop") ./modules/desktop/wayland_bar_dms.nix
        # ++ importIf (hasTag "desktop") ./modules/desktop/wayland_bar_ashell.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_bar_waybar.nix
        ++ importIf (hasTag "desktop") ./modules/desktop/wayland_bar_noctalia.nix
        ++ importIf (hasTag "desktop" || hasTag "standaloneLinux") ./modules/desktop/screenshot.nix
        # ++ importIf (hasTag "desktop") ./modules/system/desktopfile_manager.nix

        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/system/theme.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/system/xdg_mimes.nix
        ++ importIf (hasTag "gui") ./modules/services/sound_pipewire.nix

        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/system/font_i18n.nix
        ++ importIf (hasTag "dev") ./modules/system/nix_ld.nix
        ++ importIf (
          hasTag "dev" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/term/term_kitty.nix
        ++ importIf (
          (hasTag "gui" && !hasTag "wsl") || hasTag "standaloneLinux"
        ) ./modules/term/term_vte.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/term/term_ghostty.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/term/tool_grc.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/term/tool_xclip.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/apps/filemanager_yazi.nix
        ++ importIf (hasTag "dev") ./modules/apps/compat_appimage.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/apps/rclone_kopia.nix
        ++ importIf (
          (hasTag "dev" && !hasTag "wsl") || hasTag "standaloneLinux"
        ) ./modules/apps/gfw_mihomo.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/dev/git_github_gitea.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") ./modules/dev/dev_base_and_import_all.nix
        ++ importIf (hasTag "dev" || hasTag "standaloneLinux") (
          (import ./modules/pkg_locks_loader.nix { inherit pkgs lib global_settings; }).updaterModule {
            hmStandalone = StandaloneLinux;
          }
        )
        ++ importIf (hasTag "editor" || hasTag "standaloneLinux") ./modules/dev/dev_editor_extras.nix

        ++ importIf (hasTag "editor" || hasTag "standaloneLinux") ./modules/dev/ide_flowcontrol.nix
        ++ importIf (hasTag "editor" || hasTag "standaloneLinux") ./modules/dev/ide_helix.nix
        ++ importIf (
          hasTag "editor" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/dev/ide_nvim.nix
        ++ importIf (hasTag "common") ./modules/dev/ide_vim.nix
        # ++ importIf (hasTag "editor" && !hasTag "wsl") ./modules/dev/ide_antigravity.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/dev/ide_thonny.nix
        ++ importIf (
          hasTag "editor" || hasTag "standaloneLinux" || hasTag "darwin"
        ) ./modules/dev/ide_common.nix
        # ++ importIf (hasTag "dev") ./modules/dev/tool_easy_eda.nix
        ++ importIf (hasTag "standaloneLinux") ./modules/dev/tool_easy_eda.nix
        ++ importIf (hasTag "dev") ./modules/dev/dev_lot_freerouting.nix
        ++ importIf (hasTag "amd" || hasTag "intel") ./modules/dev/tool_kicad.nix

        ++ importIf (hasTag "input-method" && !hasTag "darwin") ./modules/input-method/fcitx5_rime.nix
        ++ importIf (hasTag "input-method" && !hasTag "darwin") ./modules/input-method/fcitx5_vinput.nix

        ++ importIf (hasTag "gui") ./modules/apps/filemanager_thunar.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/graphics_photocraft.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/graphics_freecad.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/graphics_openscad.nix
        ++ importIf (
          (hasTag "gui" || hasTag "standaloneLinux") && !hasTag "darwin"
        ) ./modules/apps/browser/brave.nix
        ++ importIf (hasTag "standaloneLinux" || hasTag "dailyPC") ./modules/apps/browser/chromium.nix
        #++ importIf (hasTag "dev") ./modules/apps/browser/firefox.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/office_obsidian.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/office_silverbullet.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/office_pdf.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/office_word_grid_craft.nix
        #++ importIf (hasTag "dailyPC") ./modules/apps/office_wps.nix
        ++ importIf (hasTag "dailyPC") ./modules/apps/im/qq.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/im/telegram.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/im/wechat.nix
        #  ++ importIf (hasTag "dailyPC") ./modules/apps/im/wechat_devtools.nix
        ++ importIf (hasTag "dailyPC") ./modules/apps/android_mobile_connect.nix
        ++ importIf (hasTag "dailyPC") ./modules/apps/compat_wine_bottles.nix
        ++ importIf (hasTag "gui") ./modules/apps/download_motrix_rayburst.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/mpv_imv.nix
        ++ importIf (hasTag "gui" || hasTag "standaloneLinux") ./modules/apps/music_musicfree.nix
        ++ importIf (hasTag "gui") ./modules/apps/remote_remmina.nix
        ++ importIf (hasTag "dailyPC") ./modules/apps/easytier.nix
        ++ importIf (hasTag "dailyPC") ./modules/services/virtualisation_kvm_libvirtd.nix
        ++ importIf (hasTag "wsl") ./modules/services/virtualisation_qemu_tools.nix
        ## ++ importIf (hasTag "dailyPC") ./modules/services/virtualisation_waydroid.nix
        #  ++ importIf (hasTag "desktop")./modules/services/xrdp.nix
        # ++ importIf (hasTag "dailyPC") ./modules/services/remote_sunshine.nix
        ++ importIf (hasTag "services") ./modules/services/share_samba.nix
        # ++ importIf (hasTag "dailyPC") ./modules/services/virtualisation_virtualbox.nix
        # ++ importIf (hasTag "dailyPC") ./modules/services/virtualisation_vbox_serv.nix
        ++ importIf (hasTag "services") ./modules/services/virtualisation_docker.nix

        # ++ importIf (hasTag "services") ./modules/services/db_postgresql.nix
        # ++ importIf (hasTag "services") ./modules/services/db_valkey.nix
        ++ importIf (hasTag "services") ./modules/dev/dev_db_tools.nix
        ++ importIf (hasTag "gui") ./modules/apps/creativeTools_blender.nix
        ++ importIf (hasTag "gui") ./modules/apps/creativeTools_obs_studio.nix
        #  ++ importIf (hasTag "desktop") ./modules/services/pkg_flatpak.nix
        ++ importIf (hasTag "darwin") ./modules/system/darwin_base.nix
        ++ importIf (hasTag "darwin") ./modules/apps/browser/brave_darwin.nix
        ++ importIf (hasTag "darwin") ./modules/input-method/squirrel_darwin.nix
        ++ importIf (hasTag "darwin") ./modules/input-method/doubaoime_darwin.nix
        ++ importIf (hasTag "ai" || hasTag "standaloneLinux") ./modules/ai/ai_agents.nix
        ++ importIf (hasTag "ai" || hasTag "standaloneLinux") ./modules/ai/ai_orchestration.nix;
    }
    // lib.optionalAttrs (!hasTag "standaloneLinux" && !hasTag "darwin") {
      environment.systemPackages = with pkgs; [
        coreutils-full
        expect
        psmisc
        iftop
        fd
        htop
        jq
        dos2unix
        tree
        unzip
        p7zip
        unrar
        wget
        curl
        bat
        ttyd
        inetutils
        pciutils
        usbutils
        dig
        dnslookup
        doggo
        knot-dns
        direnv

        dosfstools
        exfat
        btrfs-progs
        btrfs-snap
        ntfs3g
        davfs2
        fuse3
      ];
    };
}
