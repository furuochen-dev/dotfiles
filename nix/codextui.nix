{ pkgs, desktop }:
let
  version = "0.1.1";
  asset = "codextui-darwin-arm64.tar.gz";
  sha256 = "58a23b9ad2ee7ed4ce6a70dcbfb5cf75d3ebfc0496192f29ee0ecea4ec956ec2";
in
assert pkgs.stdenv.hostPlatform.system == "aarch64-darwin";
# Private assets need the user's gh login, unavailable in the Nix sandbox.
pkgs.writeShellScriptBin "codextui" ''
  set -euo pipefail
  cache="''${XDG_CACHE_HOME:-$HOME/.cache}/codextui/releases/${version}-${sha256}"
  if [[ ! -x "$cache/codextui" ]]; then
    mkdir -p "$cache"
    tmp=$(${pkgs.coreutils}/bin/mktemp -d "$cache/.download.XXXXXXXX")
    trap 'rm -rf "$tmp"' EXIT
    if ! ${pkgs.gh}/bin/gh release download v${version} \
      --repo github.com/furuochen-dev/codextui --pattern '${asset}' --dir "$tmp"; then
      echo 'Codextui download failed. Check gh auth status and access to furuochen-dev/codextui.' >&2
      exit 1
    fi
    (cd "$tmp" && echo '${sha256}  ${asset}' | ${pkgs.coreutils}/bin/sha256sum -c --status) || {
      echo 'Codextui SHA256 mismatch. Refusing to install.' >&2
      exit 1
    }
    /usr/bin/tar -xzf "$tmp/${asset}" -C "$tmp" codextui
    test -x "$tmp/codextui"
    mv -f "$tmp/codextui" "$cache/codextui"
    rm -rf "$tmp"
    trap - EXIT
  fi
  export CODEXTUI_TRANSPORT="''${CODEXTUI_TRANSPORT:-${if desktop then "auto" else "unix"}}"
  if [[ "$CODEXTUI_TRANSPORT" == auto ]]; then
    socket="''${CODEX_HOME:-$HOME/.codex}/app-server-control/app-server-control.sock"
    if [[ -S "$socket" ]] && ${pkgs.coreutils}/bin/timeout 2 codex app-server daemon version >/dev/null 2>&1; then
      export CODEXTUI_TRANSPORT=unix
    else
      export CODEXTUI_TRANSPORT=stdio
    fi
  fi
  exec "$cache/codextui" "$@"
''
