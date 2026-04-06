{ __findFile, den, ... }:
{
  den.default = {
    includes = [
      <den/define-user>
      den._.inputs'
      den._.self'
      <fleet/base-host>
      <fleet/nix-settings>
      <fleet/state-version>
      <fleet/hostname>
      <fleet/no-man-cache>
    ];
    home.includes = [
      <fleet/nix>
    ];
  };

  den.ctx.user.includes = [ den._.mutual-provider ];
}
