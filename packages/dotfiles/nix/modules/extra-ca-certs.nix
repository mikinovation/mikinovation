{
  lib,
  options,
  extraCaCertFiles,
  ...
}:

{
  config = lib.mkMerge [
    { security.pki.certificateFiles = extraCaCertFiles; }

    # NixOS の nix-daemon は CURL_CA_BUNDLE に nss-cacert の store パスを直接
    # 渡すため、security.pki で /etc/ssl/certs/ca-certificates.crt に証明書を
    # 足しても nix の取得には効かない。追加の証明書があるときだけ、デーモンが
    # 参照する束を差し替える。nix-darwin の nix-daemon は
    # NIX_SSL_CERT_FILE で同じ束を見ているため差し替えは要らない。
    (lib.optionalAttrs (extraCaCertFiles != [ ] && options ? systemd) {
      systemd.services.nix-daemon.environment.CURL_CA_BUNDLE =
        lib.mkForce "/etc/ssl/certs/ca-certificates.crt";
    })
  ];
}
