# Install

## Mac laptop

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/furuochen-dev/dotfiles/refs/heads/main/setup.sh)" setup.sh laptop
```

## Mac server

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/furuochen-dev/dotfiles/refs/heads/main/setup.sh)" setup.sh server
```

Setup uses Lix's default of enabling flakes and may prompt for an administrator password.

### Server software installed separately

- Xcode, installed at `/Applications/Xcode.app`.

# Update

Run this in Zsh on either Mac to pull and apply updates:

```sh
dru
```

Use `drs` to apply local changes.

## Codextui

Both Apple Silicon profiles install the `codextui` launcher. Run `gh auth login`
once with access to the private Codextui repository, then run `codextui`.
The first launch of each pinned build downloads the GitHub Release and checks
its SHA256 before caching it under `$XDG_CACHE_HOME/codextui/releases`
(default `~/.cache/codextui/releases`). Subsequent launches skip the download.

The laptop launches its own local Codex over stdio. The server connects to
its local Unix socket. Both use `codextui/init.lua`. To test the connection,
run `codextui --check-connection`. If a manual install takes precedence,
check `type -a codextui` and move the old launcher out of the way.

To roll out a new release, update the version and arm64 SHA256 in
`nix/codextui.nix`. Run `dru` on each Mac after the change lands.
