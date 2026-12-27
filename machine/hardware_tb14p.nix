{
  pkgs,
  lib,
  username,
  ...
}:

let
  # 内置数字麦克风在 PipeWire 里的名字。Mic2 是耳机孔麦克风，不要选错。
  dmicSource = "alsa_input.pci-0000_74_00.6.HiFi__Mic1__source";

  dmicInitrd =
    pkgs.runCommand "tb14p-acp6x-dmic.cpio"
      {
        nativeBuildInputs = [
          pkgs.acpica-tools
          pkgs.cpio
        ];
      }
      ''
        cat > acp6x-dmic.asl <<'EOF'
        DefinitionBlock ("", "SSDT", 2, "MYOS", "ACP6XMIC", 0x00000001)
        {
            External (\_SB.PCI0.GP17.ACP, DeviceObj)

            Scope (\_SB.PCI0.GP17.ACP)
            {
                Name (_DSD, Package (2)
                {
                    ToUUID ("daffd814-6eba-4d8c-8a91-bc9bbf4aa301"),
                    Package (1)
                    {
                        Package (2) { "AcpDmicConnected", One }
                    }
                })
            }
        }
        EOF

        mkdir -p kernel/firmware/acpi
        iasl -we -p kernel/firmware/acpi/acp6x-dmic acp6x-dmic.asl
        find kernel -exec touch -d '@1' {} +
        find kernel -print0 | LC_ALL=C sort -z | cpio --null --create --format=newc --owner=0:0 --reproducible --quiet > "$out"
      '';
in
{
  # 工程机固件没有声明内置数字麦克风，靠这块 ACPI 表告诉内核它存在。
  networking.hostName = "thinkbook";

  boot.initrd.prepend = [ "${dmicInitrd}" ];

  services.logind.settings.Login = {
    IdleAction = "ignore";
  };

  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  zramSwap.enable = lib.mkForce false;
  swapDevices = lib.mkForce [ ];
  systemd.services."create-swapfile-btrfs".enable = lib.mkForce false;

  # 把内置数字麦克风的优先级抬高，让它成为系统默认输入源，
  # 不依赖 ~/.local/state/wireplumber 里保存的选择，重装后也生效。
  services.pipewire.wireplumber.extraConfig."10-tb14p-dmic" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "node.name" = dmicSource; } ];
        actions.update-props = {
          "priority.session" = 2500;
          "priority.driver" = 2500;
        };
      }
    ];
  };

  # Vinput 的录音设备写进它自己的配置文件。只改 capture_device 这一项，
  # 文件不存在时创建一个最小配置，文件已存在时保留其他所有设置。
  # 之前这里被设成了不存在的扬声器监听源，录到的全是零，语音识别无法使用。
  home-manager.users.${username} = { lib, ... }: {
    home.activation.tb14pVinputCaptureDevice =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      vinputConfig="$HOME/.config/vinput/config.json"
      run mkdir -p "$(dirname "$vinputConfig")"
      if [ -f "$vinputConfig" ]; then
        tmpConfig="$(mktemp)"
        if ${pkgs.jq}/bin/jq --arg device "${dmicSource}" \
            '.global.capture_device = $device' "$vinputConfig" > "$tmpConfig"; then
          run mv "$tmpConfig" "$vinputConfig"
        else
          rm -f "$tmpConfig"
          echo "tb14p: $vinputConfig 不是合法 JSON，未修改 Vinput 录音设备" >&2
        fi
      else
        printf '{"global":{"capture_device":"%s"}}\n' "${dmicSource}" > "$vinputConfig"
      fi
      '';
  };
}
