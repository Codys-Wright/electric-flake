# Electric MicroVM — graphical desktop VM for local testing
# Run with: nix run .#electric-vm
# SSH with: ssh -p 2222 root@localhost (password: root)
# GUI login: carter (password: carter)
{
  fleet,
  __findFile,
  ...
}:
{
  den.hosts.x86_64-linux.electric-vm = {
    description = "Electric MicroVM — graphical desktop for local testing";
    users.carter = { };
    aspect = "electric-vm";
  };

  den.aspects.electric-vm = {
    includes = [
      (fleet.system._.microvm { graphics = true; })

      # Desktop
      (fleet.desktop { default = "gnome"; })

      # Coding
      (fleet.coding {
        editor = { default = "nvf"; };
        terminal = { default = "ghostty"; };
        shell = { default = "fish"; };
      })

      <fleet/fonts>
    ];

    nixos = { ... }: {
      time.timeZone = "America/Los_Angeles";
    };
  };
}
