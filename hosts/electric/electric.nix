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
      # Desktop — pick one default: "niri", "gnome", or "kde"
      (fleet.desktop { default = "gnome"; })
      (fleet.grub { uefi = true; theme = "minegrub"; })

      # Hardware detection
      (fleet.hardware { tailscale = true; })

      # Deployment
      (fleet.deploy { ip = "192.168.0.61"; })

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

    nixos = { ... }: {
      time.timeZone = "America/Los_Angeles";
      boot.loader.grub.configurationLimit = 15;

      # Enforce declarative passwords from config (don't allow passwd to override)
      users.mutableUsers = false;

    };
  };
}
