{
  lib,
  buildNpmPackage,
  fetchurl,
  runCommand,
  nodejs,
}:

let
  tgz = fetchurl {
    url = "https://registry.npmjs.org/@mariozechner/pi-coding-agent/-/pi-coding-agent-0.73.1.tgz";
    sha512 = "gXQh3SaZmWTfVMc4Ao5+LGbVeKvzyO7tolok0nLsZgq9nGjZx/EEU3NM8C+qUnB4Nvs2rswG5qOVgLzQkq0fHQ==";
  };
in
buildNpmPackage {
  pname = "pi-coding-agent";
  version = "0.73.1";

  # nodejs >=20.6 required by the package engines field.
  inherit nodejs;

  # devDependencies are unused at runtime since dontNpmBuild = true ships the
  # tarball's prebuilt dist. optionalDependencies pulls @mariozechner/clipboard,
  # whose prebuilt native addon cannot be loaded without patching, so drop it
  # and lose only clipboard image paste.
  src = runCommand "pi-coding-agent-src" { nativeBuildInputs = [ nodejs ]; } ''
    mkdir -p $out
    tar xzf ${tgz} -C $out --strip-components=1
    cp ${./pi-coding-agent-lock.json} $out/package-lock.json
    node -e '
      const fs = require("fs");
      const p = "'"$out"'/package.json";
      const j = JSON.parse(fs.readFileSync(p, "utf8"));
      delete j.devDependencies;
      delete j.optionalDependencies;
      fs.writeFileSync(p, JSON.stringify(j, null, 2) + "\n");
    '
  '';

  npmDepsHash = "sha256-TzlYsYNziZI1hJs+hFdykLVBdySUejT+D9Q3keZjDGc=";

  dontNpmBuild = true;

  npmFlags = [ "--ignore-scripts" ];

  meta = {
    description = "Minimal terminal coding harness extensible with TypeScript";
    homepage = "https://github.com/badlogic/pi-mono";
    license = lib.licenses.mit;
    mainProgram = "pi";
  };
}
