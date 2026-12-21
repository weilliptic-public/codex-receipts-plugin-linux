#!/bin/sh
# Undoes install.sh: puts back the Codex files it kept as *.receipts-backup,
# or removes hooks.json when there was none before.

for name in hooks.json config.toml; do
    path="$HOME/.codex/$name"
    if [ -f "$path.receipts-backup" ]; then
        mv -f "$path.receipts-backup" "$path"
        echo "restored $path"
    elif [ "$name" = hooks.json ] && [ -f "$path" ]; then
        rm -f "$path"
        echo "removed $path"
    fi
done
