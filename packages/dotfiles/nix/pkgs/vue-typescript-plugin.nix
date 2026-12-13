{
  lib,
  buildNpmPackage,
  fetchurl,
  runCommand,
}:

let
  tgz = fetchurl {
    url = "https://registry.npmjs.org/@vue/typescript-plugin/-/typescript-plugin-3.4.1.tgz";
    sha512 = "uLsPuy2LGgtQ8An/ZWRE2UISGZSUIbE1PIO3kOe9yLCp9li5N+OWEa/Dib3fKj/FPKQZztaTYIZOhe9MA2rwqA==";
  };
in
buildNpmPackage {
  pname = "vue-typescript-plugin";
  version = "3.4.1";

  src = runCommand "vue-typescript-plugin-src" { } ''
    mkdir -p $out
    tar xzf ${tgz} -C $out --strip-components=1
    cp ${./vue-typescript-plugin-lock.json} $out/package-lock.json
  '';

  npmDepsHash = "sha256-ZVBQ1f/ZWN/X38EDrLWbKtpSx77D1ydFpmMMVmg0Lgc=";

  dontNpmBuild = true;

  meta = {
    description = "Vue TypeScript plugin";
    homepage = "https://github.com/vuejs/language-tools";
    license = lib.licenses.mit;
  };
}
