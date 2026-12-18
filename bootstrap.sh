#!/usr/bin/env bash
# Fetch Rust glassy binary (alpha) with checksum verify.
set -euo pipefail
VER=v3.0.0-alpha.2
BASE="https://github.com/ath1t/Glassy/releases/download/$VER"
curl -fsSL "$BASE/glassy-$VER-x86_64" -o /tmp/glassy
curl -fsSL "$BASE/glassy-$VER-x86_64.sha256" -o /tmp/glassy.sha256
cd /tmp && sed 's|glassy-.*|glassy|' glassy.sha256 | sha256sum -c -
chmod +x /tmp/glassy
exec /tmp/glassy "$@"
