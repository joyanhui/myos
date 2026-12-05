{ pkgs, ... }:

let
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
  boot.initrd.prepend = [ "${dmicInitrd}" ];
}
