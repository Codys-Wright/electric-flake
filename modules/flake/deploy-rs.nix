# deploy-rs output wiring — reads deployment config set by fleet.deploy
# and exposes deploy.nodes for deploy-rs
{
  inputs,
  lib,
  ...
}:
{
  flake =
    let
      nixosConfigs = inputs.self.nixosConfigurations or { };
      deploymentHosts = lib.filterAttrs (
        _: cfg:
        let
          tryGetCfg = builtins.tryEval (cfg.config.deployment or { });
          d = if tryGetCfg.success then tryGetCfg.value else { };
        in
        (d.enable or false) && (d.ip or "") != ""
      ) nixosConfigs;
    in
    {
      deploy.nodes = lib.mapAttrs (
        hostName: nixosConfig:
        let
          cfg = nixosConfig.config.deployment;
          system = nixosConfig.pkgs.stdenv.hostPlatform.system;
        in
        {
          hostname = cfg.ip;
          sshUser = cfg.sshUser;
          sshOpts = [ "-o" "ConnectTimeout=10" "-p" (toString cfg.sshPort) ];
          profiles.system = {
            user = "root";
            path = inputs.deploy-rs.lib.${system}.activate.nixos nixosConfig;
          };
        }
      ) deploymentHosts;
    };

  flake-file.inputs.deploy-rs.url = "github:serokell/deploy-rs";
}
