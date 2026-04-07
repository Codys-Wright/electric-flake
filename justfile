# Electric — Carter's NixOS configuration

# Build and activate current host (auto-detects hostname)
switch:
    @just switch-host "$(hostname)"

# Switch to a specific host configuration
switch-host host:
    @echo "Switching to NixOS configuration: {{host}}"
    sudo nixos-rebuild switch --flake .#{{host}}

# Build current host without activating
build:
    @just build-host "$(hostname)"

# Build a specific host configuration
build-host host:
    @echo "Building NixOS configuration: {{host}}"
    nix build .#nixosConfigurations.{{host}}.config.system.build.toplevel

# Install a host using nixos-anywhere
# Auto-reads deployment.ip from the host config. Override with -i <ip>.
# Usage: just install electric
# Usage: just install electric -i 10.0.0.5
# Usage: just install electric --password word1-word2-word3
install host *args:
    #!/usr/bin/env bash
    set -euo pipefail

    PORT="22"
    IP=""
    PASSWORD=""
    USE_PASSWORD=false

    eval "set -- {{args}}"

    while [[ $# -gt 0 ]]; do
      case $1 in
        -p|--port)
          PORT="$2"
          shift 2
          ;;
        -i|--ip)
          IP="$2"
          shift 2
          ;;
        --password)
          PASSWORD="$2"
          USE_PASSWORD=true
          shift 2
          ;;
        *)
          echo "Unknown option: $1"
          echo "Usage: just install <hostname> [-i <ip>] [-p <port>] [--password <password>]"
          exit 1
          ;;
      esac
    done

    # Auto-detect IP from deployment config if not specified
    if [ -z "$IP" ]; then
      IP=$(nix eval ".#nixosConfigurations.{{host}}.config.deployment.ip" --raw 2>/dev/null || true)
      if [ -z "$IP" ]; then
        echo "Error: No IP specified and no deployment.ip configured for {{host}}"
        echo "Usage: just install <hostname> [-i <ip>]"
        exit 1
      fi
      echo "Using deployment.ip: $IP"
    fi

    echo "======================================"
    echo "Installing {{host}}"
    echo "======================================"
    echo "Target: installer@$IP:$PORT"
    echo ""

    if $USE_PASSWORD; then
      export SSHPASS="$PASSWORD"
      nix run github:nix-community/nixos-anywhere -- \
        --flake ".#{{host}}" \
        --target-host "installer@$IP" \
        --generate-hardware-config nixos-facter "hosts/{{host}}/facter.json" \
        --ssh-option "StrictHostKeyChecking=no" \
        --ssh-option "UserKnownHostsFile=/dev/null" \
        --ssh-option "PubkeyAuthentication=no" \
        --env-password \
        --ssh-port "$PORT" \
        --print-build-logs
    else
      nix run github:nix-community/nixos-anywhere -- \
        --flake ".#{{host}}" \
        --target-host "installer@$IP" \
        --generate-hardware-config nixos-facter "hosts/{{host}}/facter.json" \
        --ssh-option "StrictHostKeyChecking=no" \
        --ssh-option "UserKnownHostsFile=/dev/null" \
        --ssh-port "$PORT" \
        --print-build-logs
    fi

    echo ""
    echo "Installation complete!"

# Deploy to a remote host using deploy-rs
# Usage: just deploy electric
# Usage: just deploy electric --no-rollback
deploy host="electric" *args:
    #!/usr/bin/env bash
    set -e
    cd "{{justfile_directory()}}"

    NO_ROLLBACK=0
    for arg in {{args}}; do
        case "$arg" in
            --no-rollback)
                NO_ROLLBACK=1
                ;;
        esac
    done

    DEPLOY_ARGS=(--skip-checks)
    if [ "$NO_ROLLBACK" -eq 1 ]; then
        echo "Deploying to {{host}} (rollbacks DISABLED)..."
        DEPLOY_ARGS+=(--magic-rollback false --auto-rollback false)
    else
        echo "Deploying to {{host}}..."
    fi

    nix run github:serokell/deploy-rs -- \
        "${DEPLOY_ARGS[@]}" \
        --ssh-opts "-o StrictHostKeyChecking=no" \
        ".#{{host}}"

# Test a host in QEMU VM (GUI by default)
# Usage: just vm electric-vm
vm host *args:
    @echo "Starting {{host}} VM..."
    @nix run .#{{host}} -- {{args}}

# Format all nix files
fmt:
    nix run nixpkgs#nixfmt-rfc-style -- $(git ls-files '*.nix')

# Regenerate flake.nix from source modules
write-flake:
    nix run .#write-flake

# Update all flake inputs
update:
    nix flake update

# Update just the cody-flake input
update-fleet:
    nix flake update cody-flake

# Run flake checks
test:
    nix flake check

# Show flake outputs
show:
    nix flake show

# Enter dev shell
dev:
    nix develop

# Show available hosts
hosts:
    @nix eval ".#nixosConfigurations" --apply "builtins.attrNames" --json 2>/dev/null | nix run nixpkgs#jq -- -r '.[]'
