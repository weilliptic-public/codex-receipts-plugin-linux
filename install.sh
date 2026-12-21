#!/bin/sh
# Points Codex at the Linux hooks in this folder: writes ~/.codex/hooks.json
# from hooks.json here, with this folder and this machine's architecture
# (x86_64 or aarch64) filled in, and turns hooks on in ~/.codex/config.toml.
# Existing files are kept as *.receipts-backup; uninstall.sh puts them back.
#
#   sh install.sh

set -e
dir=$(cd "$(dirname "$0")" && pwd)
arch=$(uname -m)
if [ ! -f "$dir/bin/$arch/codex-audit-hook" ]; then
    echo "No bin/$arch/codex-audit-hook next to this script: in the receipts repo, run tools/linux/build-plugins.sh first" >&2
    exit 1
fi
chmod +x "$dir/bin/$arch/"* 2>/dev/null || true

codex_dir="$HOME/.codex"
mkdir -p "$codex_dir"

backup() {
    if [ -f "$1" ] && [ ! -f "$1.receipts-backup" ]; then
        cp "$1" "$1.receipts-backup"
        echo "kept the old file as $1.receipts-backup"
    fi
}

hooks="$codex_dir/hooks.json"
backup "$hooks"
sed -e "s|__PLUGIN_DIR__|$dir|g" -e "s|__ARCH__|$arch|g" "$dir/hooks.json" > "$hooks"
echo "wrote $hooks"

config="$codex_dir/config.toml"
backup "$config"
if [ -f "$config" ] && grep -Eq '^[[:space:]]*hooks[[:space:]]*=[[:space:]]*true' "$config"; then
    echo "config.toml already turns hooks on"
elif [ -f "$config" ] && grep -q '^\[features\]' "$config"; then
    sed -i 's/^\[features\][[:space:]]*$/[features]\nhooks = true/' "$config"
    echo "added hooks = true under [features] in $config"
else
    printf '\n[features]\nhooks = true\n' >> "$config"
    echo "added [features] hooks = true to $config"
fi
echo "Start codex and trust the hooks when it asks; /hooks lists them."
