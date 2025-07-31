#!/usr/bin/env bash
GEN_DIR=$(dirname "$0")/../gen

if [ $# -lt 2 ]; then
    echo "Usage: $0 <source> <destination>"
    exit 1
fi

scp -o UserKnownHostsFile="$GEN_DIR/known_hosts" "$@"