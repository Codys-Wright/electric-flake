{
  den,
  fleet,
  __findFile,
  ...
}:
{
  den.hosts.x86_64-linux = {
    electric = {
      description = "Carter's desktop system";
      users.carter = { };
      aspect = "electric";
    };
  };

  den.aspects.electric = {
    # Forward desktop homeManager blocks (niri config, GTK themes, etc.) to users.
    provides.to-users.includes = [ <fleet.desktop/home> ];

    includes = [
      <fleet/unfree>

      # Desktop — pick one default: "niri", "gnome", or "kde"
      (fleet.desktop { default = "gnome"; })
      (fleet.lanzaboote { })

      # Hardware detection
      (fleet.hardware { tailscale = true; })

      # Deployment
      (fleet.deploy { ip = "100.65.190.11"; })

      # Theming
      <fleet/stylix>

      # Fonts
      <fleet/fonts>

      # System
      <fleet/kernel>
      <fleet.system/avahi>
      <fleet.system/printing>
      # TODO: virtualization has a qemu.package duplication issue with den — fix upstream
      # <fleet.system/virtualization>

      # Disk
      (<fleet.system/disk> {
        type = "btrfs-impermanence";
        device = "/dev/nvme0n1";
      })
    ];

    nixos = { pkgs, ... }: {
      time.timeZone = "America/Los_Angeles";

      # Enable UEFI shell to find Windows EFI device handle
      # Boot into it, run: map -c
      # Then try: HDxxx:\EFI\Microsoft\Boot\Bootmgfw.efi
      # Once found, set boot.loader.systemd-boot.windows below
      boot.loader.systemd-boot.edk2-uefi-shell.enable = true;

      # TODO: uncomment once device handle is known from UEFI shell
      # boot.loader.systemd-boot.windows."Windows" = {
      #   title = "Windows";
      #   efiDeviceHandle = "HD0c1";  # Replace with actual handle
      # };

      # Windows dual-boot entry (Samsung SSD EFI partition)
      boot.loader.systemd-boot.windows."Windows" = {
        title = "Windows";
        efiDeviceHandle = "HD0b65535a2";
        sortKey = "z_windows";
      };

      # Don't wait 2 minutes for user sessions to stop on shutdown
      systemd.settings.Manager.DefaultTimeoutStopSec = "15s";

      # NTFS support
      boot.supportedFilesystems = [ "ntfs-3g" ];

      # Permanent drive mounts
      fileSystems."/run/media/carter/storage" = {
        device = "/dev/disk/by-uuid/DC92EE3E92EE1CB0";
        fsType = "ntfs-3g";
        options = [ "rw" "uid=1000" "gid=100" "nofail" "noauto" "x-systemd.automount" "x-systemd.idle-timeout=0" ];
      };
      fileSystems."/run/media/carter/windows" = {
        device = "/dev/disk/by-uuid/E0F87CCFF87CA606";
        fsType = "ntfs-3g";
        options = [ "rw" "uid=1000" "gid=100" "nofail" "noauto" "x-systemd.automount" "x-systemd.idle-timeout=0" ];
      };
      fileSystems."/run/media/carter/games" = {
        device = "/dev/disk/by-uuid/5ECE9AC5CE9A94BD";
        fsType = "ntfs-3g";
        options = [ "rw" "uid=1000" "gid=100" "nofail" "noauto" "x-systemd.automount" "x-systemd.idle-timeout=0" ];
      };

      # Enforce declarative passwords from config (don't allow passwd to override)
      users.mutableUsers = false;

    };
  };
}
