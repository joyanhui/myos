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
    "raw_os_work_amd"
    "amd"
    "intel"
    "otherlinux"
  ];

  unknownTags = lib.subtractLists knownTags moduleTags;
  hasTag = tag: lib.elem tag moduleTags;
  StandaloneLinux = hasTag "otherlinux";
  importIf = lib.optional;
  importSystemIf = condition: importIf (condition && !StandaloneLinux);
in
assert lib.assertMsg (unknownTags == [ ])
  "未知 module tag: ${lib.concatStringsSep ", " unknownTags}（合法: ${lib.concatStringsSep ", " knownTags}）";
{
  inherit StandaloneLinux;

  module =
    {
      pkgs,
      lib,
      username,
      global_settings,
      inputs,
      ...
    }:
    let
      extract =
        file:
        let
          mod = (import file) {
            inherit
              pkgs
              lib
              username
              moduleTags
              global_settings
              inputs
              ;
            config = { };
          };
        in
        mod.home-manager.users.${username} or { };
      importHomeIf = condition: file: importIf condition (if StandaloneLinux then extract file else file);
    in
    {
      imports =
        [ ]

        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/system/env_manager.nix
        ++ importSystemIf (hasTag "desktop") ./modules/system/env_manager_wayland.nix
        ++ importSystemIf (hasTag "wsl") ./modules/system/env_manager_wsl.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/system/home_user_config.nix
        ++ importSystemIf (hasTag "common") ./modules/system/networking_firewall_config.nix
        ++ importSystemIf (hasTag "common") ./modules/system/nix_config.nix
        ++ importSystemIf (hasTag "common") ./modules/system/system_defaults.nix
        ++ importSystemIf (hasTag "common") ./modules/system/zram.nix
        ++ importSystemIf (hasTag "raw_os_work_amd") ./modules/system/no_sleep.nix
        ++ importSystemIf (hasTag "wsl") ./modules/system/swap_zram_wsl.nix
        ++ importSystemIf (hasTag "common") ./modules/services/openssh.nix
        ++ importSystemIf (hasTag "common") ./modules/services/cron.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/term/shell_bash.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/term/shell_tmux.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/term/shell_zellij.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/term/shell_fish.nix
        ++ importHomeIf (hasTag "common" || hasTag "otherlinux") ./modules/term/shell_zsh.nix
        ++ importSystemIf (hasTag "dev") ./modules/term/shell_nu.nix
        ++ importSystemIf (hasTag "common") (import "${global_settings.secretRelDir}/user_credentials.nix")
        ++ importHomeIf (
          hasTag "common" || hasTag "otherlinux"
        ) "${global_settings.secretRelDir}/sensitive_env.nix"

        ++ importSystemIf (hasTag "amd" || hasTag "intel") ./modules/services/bluetooth.nix
        ++ importSystemIf (hasTag "desktop" && !hasTag "wsl") ./modules/services/power_profiles_daemon.nix
        ++ importSystemIf (hasTag "amd" || hasTag "intel") ./modules/services/mnt_autofs.nix
        ++ importSystemIf (
          (hasTag "amd" || hasTag "intel") && hasTag "gui"
        ) ./modules/apps/recovery_testdisk.nix
        ++ importSystemIf (hasTag "amd") ./machine/hardware/amd.nix
        ++ importSystemIf (hasTag "intel") ./machine/hardware/intel.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/graphics_tools.nix
        ++ importSystemIf (hasTag "common") ./modules/apps/fastfetch.nix

        ++ importSystemIf (hasTag "amd") ./modules/services/input_keybord_map.nix

        ++ importSystemIf (hasTag "desktop") ./modules/desktop/swaylock.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_wm_base.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_rofi.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_wm_niri.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_wm_umbriel.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_copyq.nix
        # ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_bar_dms.nix
        # ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_bar_ashell.nix
        ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_bar_waybar.nix
        # ++ importSystemIf (hasTag "desktop") ./modules/desktop/wayland_bar_noctalia.nix
        ++ importHomeIf (hasTag "desktop" || hasTag "otherlinux") ./modules/desktop/screenshot.nix
        # ++ importSystemIf (hasTag "desktop") ./modules/system/desktopfile_manager.nix

        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/system/theme.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/system/xdg_mimes.nix
        ++ importSystemIf (hasTag "gui") ./modules/services/sound_pipewire.nix

        ++ importIf (hasTag "dev" || hasTag "otherlinux") ./modules/system/font_i18n.nix
        ++ importSystemIf (hasTag "dev") ./modules/system/nix_ld.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/term/term_kitty.nix
        ++ importSystemIf (hasTag "dev") ./modules/term/term_rio.nix
        # ++ importHomeIf (hasTag "otherlinux") ./modules/term/term_rio.nix
        ++ importHomeIf ((hasTag "gui" && !hasTag "wsl") || hasTag "otherlinux") ./modules/term/term_vte.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/term/term_ghostty.nix
        ++ importIf (hasTag "dev" || hasTag "otherlinux") ./modules/term/tool_grc.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/term/tool_xclip.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/apps/filemanager_yazi.nix
        ++ importSystemIf (hasTag "dev") ./modules/apps/compat_appimage.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/apps/rclone_kopia.nix
        ++ importIf ((hasTag "dev" && !hasTag "wsl") || hasTag "otherlinux") ./modules/apps/gfw_mihomo.nix
        ++ importHomeIf (hasTag "dev" || hasTag "otherlinux") ./modules/dev/git_github_gitea.nix
        ++ importIf (hasTag "dev" || hasTag "otherlinux") ./modules/dev/dev_base_and_import_all.nix
        ++ importIf (hasTag "dev" || hasTag "otherlinux") (
          (import ./modules/pkg_locks_loader.nix { inherit pkgs lib global_settings; }).updaterModule {
            hmStandalone = StandaloneLinux;
          }
        )
        ++ importIf (hasTag "editor" || hasTag "otherlinux") ./modules/dev/dev_editor_extras.nix

        ++ importHomeIf (hasTag "editor" || hasTag "otherlinux") ./modules/dev/ide_helix.nix
        ++ importHomeIf (hasTag "editor" || hasTag "otherlinux") ./modules/dev/ide_nvim.nix
        # ++ importSystemIf (hasTag "editor" && !hasTag "wsl") ./modules/dev/ide_antigravity.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/dev/ide_thonny.nix
        ++ importHomeIf (hasTag "editor" || hasTag "otherlinux") ./modules/dev/ide_common.nix
        ++ importHomeIf (hasTag "editor" || hasTag "otherlinux") ./modules/dev/tool_lazygit.nix
        # ++ importSystemIf (hasTag "dev") ./modules/dev/tool_easy_eda.nix
        ++ importHomeIf (hasTag "otherlinux") ./modules/dev/tool_easy_eda.nix

        ++ importIf (hasTag "input-method" || hasTag "otherlinux") ./modules/input-method/fcitx5_rime.nix
        ++ importSystemIf (hasTag "wsl") ./modules/input-method/fcitx5_rime_wsl.nix
        ++ importHomeIf (hasTag "input-method" || hasTag "otherlinux") ./modules/input-method/voxtype.nix

        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/filemanager_thunar.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/graphics_gimp3.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/graphics_freecad.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/graphics_openscad.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/browser/brave.nix
        #++ importSystemIf (hasTag "dailyPC") ./modules/apps/browser/chromium.nix
        #++ importSystemIf (hasTag "dev") ./modules/apps/browser/firefox.nix
        #./modules/apps/browser/free_download_manager.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/browser/google_chrome.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/office_obsidian.nix
        #++ importSystemIf (hasTag "dailyPC") ./modules/apps/office_wps.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/apps/im/qq.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/im/telegram.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/im/wechat.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/apps/im/wechat_devtools.nix
        ## ++ importSystemIf (hasTag "dailyPC") ./modules/apps/android_mobile_connect.nix
        ++ importSystemIf (hasTag "dailyPC") ./modules/apps/compat_wine_bottles.nix
        ++ importSystemIf (hasTag "gui") ./modules/apps/download_motrix_rayburst.nix
        ++ importHomeIf (hasTag "gui" || hasTag "otherlinux") ./modules/apps/media_vlc.nix
        # ++ importSystemIf (hasTag "gui") ./modules/apps/music_musicfree.nix
        ++ importHomeIf (hasTag "otherlinux") ./modules/apps/music_musicfree.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/apps/office_trilium_next_desktop.nix
        #++ importSystemIf (hasTag "services") ./modules/apps/pkg_nginx.nix
        #  ++ importSystemIf (hasTag "gui")./modules/apps/remote_todesk.nix
        ++ importSystemIf (hasTag "gui") ./modules/apps/remote_remmina.nix
        ++ importSystemIf (hasTag "dailyPC") ./modules/services/virtualisation_kvm_libvirtd.nix
        ++ importSystemIf (hasTag "wsl") ./modules/services/virtualisation_qemu_tools.nix
        ## ++ importSystemIf (hasTag "dailyPC") ./modules/services/virtualisation_waydroid.nix
        #  ++ importSystemIf (hasTag "desktop")./modules/services/xrdp.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/services/remote_sunshine.nix
        ++ importSystemIf (hasTag "services") ./modules/services/share_samba.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/services/virtualisation_virtualbox.nix
        # ++ importSystemIf (hasTag "dailyPC") ./modules/services/virtualisation_vbox_serv.nix
        ++ importSystemIf (hasTag "services") ./modules/services/virtualisation_docker.nix

        # ++ importSystemIf (hasTag "services") ./modules/services/db_postgresql.nix
        # ++ importSystemIf (hasTag "services") ./modules/services/db_valkey.nix
        ++ importSystemIf (hasTag "services") ./modules/dev/dev_db_tools.nix
        ++ importSystemIf (hasTag "gui") ./modules/apps/creativeTools_blender.nix
        ++ importSystemIf (hasTag "gui") ./modules/apps/creativeTools_obs_studio.nix
        # ++ importSystemIf (hasTag "services") ./modules/services/opencode_web.nix
        #  ++ importSystemIf (hasTag "desktop") ./modules/services/pkg_flatpak.nix
        ++ importHomeIf (hasTag "ai" || hasTag "otherlinux") ./modules/ai/ai_common.nix
        # ++ importSystemIf (hasTag "ai" && !hasTag "wsl") ./modules/ai/cc_switch.nix
        ++ importHomeIf (hasTag "otherlinux") ./modules/ai/cc_switch.nix
        # ++ importSystemIf (hasTag "ai") ./modules/ai/chatgpt_gui_cli.nix
        ++ importHomeIf (hasTag "otherlinux") ./modules/ai/chatgpt_gui_cli.nix
      # ++ importSystemIf (hasTag "ai") ./modules/ai/ollama_llama_cpp.nix
      ;
    }
    // lib.optionalAttrs (!hasTag "otherlinux") {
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
