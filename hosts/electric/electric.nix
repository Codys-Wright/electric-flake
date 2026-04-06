{
  fleet,
  __findFile,
  ...
}: {
  den.hosts.x86_64-linux = {
    electric = {
      description = "Carter's desktop system";
      users.carter = {};
      aspect = "electric";
    };
  };

  den.aspects.electric = {
    includes = [
      <fleet/fonts>

      # Desktop — pick one: "niri", "gnome", or "kde"
      (fleet.desktop {default = "gnome";})
      (fleet.grub {uefi = true;})

      # Hardware
      (fleet.hardware {})

      # Apps
      <fleet/apps>

      # Coding
      (fleet.coding {
        editor = { default = "nvf"; };
        terminal = { default = "ghostty"; };
        shell = { default = "fish"; };
      })

      # Disk — update device to match the actual disk
      # (<fleet.system/disk> {
      #   type = "btrfs-impermanence";
      #   device = "/dev/nvme0n1";
      # })
    ];

    nixos = {lib, ...}: {
      time.timeZone = "America/Los_Angeles";
      boot.loader.grub.configurationLimit = 15;
    };
  };
}
