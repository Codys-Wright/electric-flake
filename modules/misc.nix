# Misc packages — easy place to add whatever Carter needs
{ den, ... }:
{
  den.aspects.carter-misc = {
    description = "Miscellaneous packages and config for Carter";

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          # Add system-wide packages here
            mari0
            qjackctl
            p7zip-rar
            carla
            raysession
            davinci-resolve
            dexed



        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          # Add user packages here
        ];
      };
  };
}
