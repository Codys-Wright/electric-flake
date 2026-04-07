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
      (<den/user-shell> "fish")
      (<fleet.user/password> { method = "plain"; value = "1234"; })
    ];

    homeManager =
      { ... }:
      {
        programs.ssh.enable = true;
      };
  };
}
