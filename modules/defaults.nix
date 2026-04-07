{ __findFile, den, ... }:
{
  # Timestamp-based backup for home-manager file conflicts
  den.aspects.hm-backup = {
    description = "Renames conflicting home-manager backup files with a timestamp suffix";
    os =
      { pkgs, ... }:
      let
        hm-backup = pkgs.writeShellScript "hm-backup" ''
          mv -- "$1" "$1.hm-backup-$(date +%Y%m%d%H%M%S)"
        '';
      in
      {
        home-manager.backupCommand = "${hm-backup}";
      };
  };

  den.default = {
    includes = [
      den.aspects.hm-backup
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
