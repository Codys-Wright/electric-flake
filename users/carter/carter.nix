{
  fleet,
  den,
  __findFile,
  ...
}:
{
  den.homes.x86_64-linux.carter = {
    userName = "carter";
    aspect = "carter";
  };

  den.aspects.carter = {
    description = "Carter user configuration";

    includes = [
      <den/primary-user>
      <fleet/apps>
      <fleet.music/production>
      (<fleet.user/password> {
        method = "hashed";
        value = "$6$OUfl.yamDHnNiKEa$Q0.oJzvlBWb6d.p60tapv5.YqzQPrQx3eXcC5DrL5gCADyeAMBlHP4h.iyDkbc2E1V6W9hMNxROW4cRQi6UZt0";
      })
    ];

    homeManager =
      { ... }:
      {
        programs.ssh.enable = true;
      };
  };
}
