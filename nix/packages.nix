{ desktop, pkgs }:
with pkgs;
let
  lua = neovim-unwrapped.lua;
  cppjieba = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "cppjieba";
    version = "5.6.7";
    src = fetchurl {
      url = "https://github.com/neo451/jieba.nvim/releases/download/${finalAttrs.version}/cppjieba-${finalAttrs.version}-1.macosx-aarch64.rock";
      hash = "sha256-/R0pnX5Gd2mUPZZQgsWeX6n7ajhr+lm3q6hVQEJvtBk=";
    };
    nativeBuildInputs = [ unzip ];
    dontUnpack = true;
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      unzip -q "$src" 'lib/*' 'conf/*' -d "$out"
      runHook postInstall
    '';
    meta.platforms = [ "aarch64-darwin" ];
  });
in
[
  # Search: https://search.nixos.org/packages
  (neovim.override {
    # jieba-lua's word motions require the native utf8.next function.
    wrapperArgs = [
      "--prefix"
      "LUA_CPATH"
      ";"
      "${lua.pkgs.luautf8}/lib/lua/${lua.luaversion}/?.so;;"
    ] ++ lib.optionals (stdenv.hostPlatform.system == "aarch64-darwin") [
      "--prefix"
      "LUA_CPATH"
      ";"
      "${cppjieba}/lib/?.so"
      "--set"
      "NVIM_CPPJIEBA_DICT"
      "${cppjieba}/conf"
    ];
  })
  starship
  lsd
  fd
  ripgrep
  gh
  (import ./codextui.nix { inherit pkgs desktop; })
  git
  curl
  fastfetch
  yazi
  less
  coreutils
  iperf3
  ffmpeg
  mpv
  zoxide
]
++ lib.optionals desktop [
  typst
  elan
  nodejs
  jdk21
  gradle
  (python3.withPackages (ps: [ ps.pylint ]))
  ollama
  darktable
  kitty
  (jankyborders.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # Nix-wrapped Kitty reports zero corner radii on macOS 27.
      substituteInPlace src/windows.c \
        --replace-fail 'radius = radius > 0 ? radius : 9;' \
                       'radius = radius > 0 ? radius : (strcmp(pid_name_buffer, ".kitty-wrapped") == 0 || strcmp(pid_name_buffer, "kitty") == 0 ? 16 : 9);'
    '';
  }))
  iina
]
++ lib.optionals (!desktop) [
  glow
  kitty.kitten
  (stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "codex";
    version = "0.172.0";

    src = fetchurl {
      url = "https://github.com/openai/codex/releases/download/rust-v${finalAttrs.version}/codex-package-aarch64-apple-darwin.tar.zst";
      hash = "sha256-R1q8U8NJ6oAt3Zyw2xN2vvewVTtigsguRC56oJc82aU=";
    };

    nativeBuildInputs = [ zstd ];
    dontUnpack = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      zstd -dc "$src" | tar -xf - -C "$out"
      test -x "$out/bin/codex"
      runHook postInstall
    '';

    meta.mainProgram = "codex";
  }))
]
