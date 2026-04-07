{ __findFile, den, inputs, ... }:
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

  # Import spicetify HM module once (avoids double-declaration from den context duplication)
  den.aspects.spicetify-hm-module = {
    description = "Spicetify home-manager module import";
    os =
      { ... }:
      {
        home-manager.sharedModules = [
          inputs.cody-flake.inputs.spicetify-nix.homeManagerModules.default
        ];
      };
  };

  den.default = {
    includes = [
      den.aspects.hm-backup
      den.aspects.spicetify-hm-module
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
