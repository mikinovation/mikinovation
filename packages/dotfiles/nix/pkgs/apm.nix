{
  stdenv,
  fetchurl,
  autoPatchelfHook,
  zlib,
  lib,
}:

let
  sources = {
    x86_64-linux = {
      target = "apm-linux-x86_64";
      hash = "sha256-9bUAQIdjCsW+awOMU89wGGHFExLAw59HiED0OcaDqac=";
    };
    aarch64-darwin = {
      target = "apm-darwin-arm64";
      hash = "sha256-vQ5JyA3ldT8DZSbwpJpBTuk9i57bWPEWyMFUlOyA5h0=";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "apm: unsupported platform ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation rec {
  pname = "apm";
  version = "0.40.1";

  src = fetchurl {
    url = "https://github.com/microsoft/apm/releases/download/v${version}/${source.target}.tar.gz";
    inherit (source) hash;
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ zlib ];

  unpackPhase = ''
    tar -xzf $src
  '';

  installPhase = ''
    mkdir -p $out/libexec/apm $out/bin
    cp -r ${source.target}/* $out/libexec/apm/
    chmod +x $out/libexec/apm/apm
    ln -s $out/libexec/apm/apm $out/bin/apm
  '';

  meta = {
    description = "Agent Package Manager - dependency manager for AI agents";
    homepage = "https://github.com/microsoft/apm";
    platforms = builtins.attrNames sources;
  };
}
