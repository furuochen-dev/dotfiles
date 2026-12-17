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

## Yazi

Launch Yazi with `y` in Zsh. Press `q` to exit and change the shell's working
directory to the folder you were browsing. Press `Q` to exit without changing
the shell's directory.

## Codextui

Both Apple Silicon profiles install the `codextui` launcher. Run `gh auth login`
once with access to the private Codextui repository, then run `codextui`.
Run `codextui` to resume the last conversation or `codextui new` to start
a new one in the current directory.
The first launch of each pinned build downloads the GitHub Release and checks
its SHA256 before caching it under `$XDG_CACHE_HOME/codextui/releases`
(default `~/.cache/codextui/releases`). Subsequent launches skip the download.

The laptop reuses a running local Codex daemon to share sessions. If no
daemon responds, it launches a private stdio process. The server uses its
local Unix socket. To force a mode, run `CODEXTUI_TRANSPORT=stdio codextui`
or `CODEXTUI_TRANSPORT=unix codextui`. A session held by a separate writer
must be released in that client before another server can resume it. Both use `codextui/init.lua`. To test the connection,
run `codextui --check-connection`. If a manual install takes precedence,
check `type -a codextui` and move the old launcher out of the way.

To roll out a new release, update the version and arm64 SHA256 in
`nix/codextui.nix`. Run `dru` on each Mac after the change lands.
