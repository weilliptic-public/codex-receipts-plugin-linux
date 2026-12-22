# Weilliptic Receipts — Codex Plugin for Linux

AI code provenance on [WeilChain](https://console.weilliptic.ai/dashboard). Every AI-generated code change is cryptographically receipted and persisted on-chain for audit, compliance, and knowledge reuse. This is the Linux build, for Linux machines and **WSL on Windows**, on x86_64 and arm64; on macOS use [`codex-receipts-plugin`](https://github.com/weilliptic-public/codex-receipts-plugin), on Windows [`codex-receipts-plugin-windows`](https://github.com/weilliptic-public/codex-receipts-plugin-windows).

## Install

On the machine where Codex runs (in WSL, inside WSL). **Use one way only**: both write the same hooks, and with both every hook would run twice, recording and debiting twice.

### From the Weilliptic Codex marketplace (Codex 0.177 or later)

The plugin is listed in [`codex-plugins-marketplace`](https://github.com/weilliptic-public/codex-plugins-marketplace), next to the macOS and Windows ones:

```bash
codex plugin marketplace add weilliptic-public/codex-plugins-marketplace
codex plugin add weilliptic-receipts-linux@weilliptic-codex
```

If `codex plugin add` waits without finishing, add `--disable remote_plugin` (it skips OpenAI's online catalog). Then start Codex and trust the hooks when it asks; `/hooks` lists them. Update with `codex plugin marketplace upgrade`; remove with `codex plugin remove weilliptic-receipts-linux@weilliptic-codex`.

### With the install script

```bash
git clone https://github.com/weilliptic-public/codex-receipts-plugin-linux.git ~/.weilliptic/codex-receipts-plugin-linux
sh ~/.weilliptic/codex-receipts-plugin-linux/install.sh
```

The installer writes `~/.codex/hooks.json` pointing at this folder, for this machine's processor (`x86_64` or `aarch64`), and turns on `[features] hooks = true` in `~/.codex/config.toml`. Files it replaces are kept as `*.receipts-backup`.

Then start Codex and choose **Trust all and continue** when it shows **Hooks need review**; `/hooks` lists them. Codex in VS Code (including VS Code Remote) uses the same hooks. Keep the cloned folder: the hooks run from it.

## Prerequisites

- Linux on x86_64 or arm64 (any distribution: the hooks are static binaries), or WSL 2 on Windows
- [Codex CLI](https://github.com/openai/codex) (`npm install -g @openai/codex`), or Codex in VS Code; 0.177 or later for the marketplace
- `git`
- Your Weilliptic wallet, exported from the browser extension as `wallet.wc`

**Where the wallet goes:** the hooks look for `wallet.wc` in your Downloads folder (`~/Downloads`, or the one your desktop names). **In WSL** they also find it in your **Windows** Downloads folder, where the browser on Windows saves it. To keep the wallet somewhere else, link it into Downloads (`ln -s /path/to/wallet.wc ~/Downloads/wallet.wc`) or set `WEILLIPTIC_ACCOUNT_FILE` in `~/.bashrc` or `~/.profile`.

## Update (install script)

```bash
git -C ~/.weilliptic/codex-receipts-plugin-linux pull
```

## Remove (install script)

To move to the marketplace, remove the script install first.

```bash
sh ~/.weilliptic/codex-receipts-plugin-linux/uninstall.sh
```

This puts back the files the installer kept, or removes `hooks.json` if there was none. Then delete the folder.

## What It Does

Every time Codex writes or edits a file:

1. **PreToolUse** — checks your token balance (blocks if exhausted)
2. **PostToolUse** — builds a TraceRecord with exact line ranges, uploads to cloud storage, posts receipt hash on-chain, debits tokens
3. **Stop** — links the prompt to its receipts for semantic search
4. **git commit** — consolidates all receipts under the commit hash on-chain

## Viewing Receipts

Open the [Weilliptic block explorer](https://console.weilliptic.ai/dashboard) or the [Codensics](https://codensics.weilliptic.ai) dashboard to view receipted changes, session transcripts, and similar prompts.

## Hooks

| Event | Purpose |
|---|---|
| SessionStart | Install the git hooks (`post-commit`, `reference-transaction`), clear stale prompts |
| UserPromptSubmit | Cache prompt for later linkage |
| PreToolUse | Balance gating (free-tier cap / org token balance) |
| PostToolUse | Receipt creation (TraceRecord → cloud storage → on-chain) |
| Stop | Collect receipts, write prompt + receipts to `.prompts` |

The hooks are in `bin/x86_64/` and `bin/aarch64/`; `bin/<arch>/SHA256SUMS.txt` lists their SHA-256. Add `.weilliptic/` to your projects' `.gitignore`.

## License

Proprietary — Copyright (c) Weilliptic Inc. All rights reserved.
