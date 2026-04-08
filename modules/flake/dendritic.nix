{ inputs, lib, ... }:
{
  imports = [
    (inputs.flake-file.flakeModules.dendritic)
    (inputs.den.flakeModules.dendritic)
  ];

  # Framework inputs
  flake-file.inputs.flake-file.url = lib.mkDefault "github:vic/flake-file";
  flake-file.inputs.den.url = lib.mkDefault "github:vic/den";
  flake-file.inputs.import-tree.url = lib.mkDefault "github:vic/import-tree";
  flake-file.inputs.systems.url = lib.mkDefault "github:nix-systems/default";

  # Fleet flake — provides the fleet namespace (aspects as batteries)
  flake-file.inputs.fleet.url = lib.mkDefault "github:Codys-Wright/nix-config";
  flake-file.inputs.fleet.inputs.nixpkgs.follows = "nixpkgs";

  flake-file = {
    description = "Electric — Carter's NixOS configuration";
    outputs = lib.mkForce ''
      inputs:
        inputs.flake-parts.lib.mkFlake { inherit inputs; } {
          imports = [
            (inputs.import-tree ./modules)
            (inputs.import-tree ./hosts)
            (inputs.import-tree ./users)
          ];
        }
    '';
  };
}
