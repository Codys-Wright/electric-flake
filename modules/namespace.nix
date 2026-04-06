{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = [
    # Import the fleet namespace from Cody's flake (all fleet.* aspects as batteries)
    (inputs.den.namespace "fleet" inputs.cody-flake)
  ];

  # Enable den angle brackets syntax
  _module.args.__findFile = den.lib.__findFile;

  # Enable home-manager class for all users
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
