{
  pkgs,
  lib,
  extraCaCertFiles,
  ...
}:

let
  # npm は node の TLS を使うため、追加の証明書は NODE_EXTRA_CA_CERTS で渡す。
  # 複数指定された場合は1つの PEM にまとめる。
  nodeCaBundle =
    if builtins.length extraCaCertFiles == 1 then
      builtins.head extraCaCertFiles
    else
      pkgs.runCommand "extra-ca-certs.pem" { } ''
        cat ${lib.concatStringsSep " " (map toString extraCaCertFiles)} > $out
      '';
in

{
  home.packages = with pkgs; [
    # Node.js LTS version (includes npm by default)
    nodejs_22

    pnpm

    # Package managers
    yarn

    # Development tools
    typescript
    typescript-language-server
    eslint
    prettier
  ];

  home.sessionVariables = lib.optionalAttrs (extraCaCertFiles != [ ]) {
    NODE_EXTRA_CA_CERTS = nodeCaBundle;
  };

  # Create .npmrc configuration
  home.file.".npmrc".text = ''
    save-exact=true
    engine-strict=true
  '';
}
