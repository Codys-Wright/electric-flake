{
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
    provides.to-users.includes = [
      <fleet.desktop._.environment._.niri/home>
      <fleet.desktop._.environment._.gnome/home>
      <fleet.desktop._.environment._.kde._.themes._.mactahoe/home>
      <fleet/mactahoe>
    ];

    includes = [
      # Desktop — pick one default: "niri", "gnome", or "kde"
      (fleet.desktop { default = "gnome"; })
      (fleet.grub { uefi = true; theme = "minegrub"; })

      # Hardware detection
      (fleet.hardware { })

      # Deployment
      (fleet.deploy { ip = "192.168.0.61"; })

      # Fonts
      <fleet/fonts>

      # Coding
      (fleet.coding {
        editor = { default = "nvf"; };
        terminal = { default = "ghostty"; };
        shell = { default = "fish"; };
      })

      # Disk — update device to match actual disk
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
