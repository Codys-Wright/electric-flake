# Electric — Carter's NixOS configuration

# Build and activate current host
switch:
    sudo nixos-rebuild switch --flake .

# Build without activating
build host="electric":
    nixos-rebuild build --flake .#{{host}}

# Format all nix files
fmt:
    nixfmt .

# Regenerate flake.nix from source modules
write-flake:
    nix run .#write-flake

# Update all flake inputs
update:
    nix flake update

# Run flake checks
test:
    nix flake check

# Enter dev shell
dev:
    nix develop
