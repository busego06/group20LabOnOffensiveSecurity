#!/usr/bin/env bash

# Message for the usage of the bash file
usage() {
    echo "Usage: $0 <interface> [--dryrun]"
}

# Checks if needed dependency is installed on device
checkDependency() {
    local dependency="$1"

    if ! command -v "$dependency" >/dev/null 2>&1; then
        echo "Error: $dependency is not installed"
        return 1
    fi

    return 0
}

# Show network info only if dry run flag is disabled
showNetworkInfo() {
    local dryRun="$1"

    if [ "$dryRun" = true ]; then
        echo "[DRY RUN] Would inspect network configuration"
    else
        ip addr
    fi
}

main() {
    # Validation arg count
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
        usage
        exit 1
    fi

    # Store the first command line argument in variable interface
    local interface="$1"
    local dry_Run=false

    # Check for dryrun flag
    if [ "$#" -eq 2 ]; then
        if [ "$2" = "--dryrun" ]; then
            dryRun=true
        else
            echo "Error: Unknown flag $2"
            usage
            exit 1
        fi
    fi
    
    # Output interface (can be anything at the moment)
    echo "ARP module started"
    echo "Network interface: $interface"
    echo "Dry run: $dryRun"

    if [ "$dryRun" = false ]; then
        if ! checkDependency ip; then
            exit 1
        fi
    fi

    showNetworkInfo "$dryRun"
}

main "$@"