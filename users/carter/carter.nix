{
  fleet,
  den,
  __findFile,
  ...
}: {
  den.homes.x86_64-linux.carter = {
    userName = "carter";
    aspect = "carter";
  };

  den.aspects.carter = {
    description = "Carter user configuration";

    includes = [
      <den/primary-user>

      # Coding, apps, gaming, music — included at user level so den
      # forwards both nixos and homeManager blocks correctly.
      (fleet.coding {
        editor = {default = "nvf";};
        terminal = {default = "ghostty";};
        shell = {default = "nushell";};
      })
      <fleet/apps>
      <fleet/gaming>
      (fleet.git-identity { name = "electricsss"; email = "electricsss@users.noreply.github.com"; })
      <fleet.music/production>
      <fleet/utils>
      (<fleet.apps/default-browser> "brave")
      (<fleet.apps/default-file-manager> "nautilus")
      den.aspects.carter-misc
      (<fleet.user/password> {
        method = "hashed";
        value = "$6$OUfl.yamDHnNiKEa$Q0.oJzvlBWb6d.p60tapv5.YqzQPrQx3eXcC5DrL5gCADyeAMBlHP4h.iyDkbc2E1V6W9hMNxROW4cRQi6UZt0";
      })
    ];

    homeManager = {...}: {
      programs.ssh.enable = true;
    };
  };
}
