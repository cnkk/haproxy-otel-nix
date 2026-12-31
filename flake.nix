{
  description = "HAProxy with OpenTelemetry, latest stable and LTS, with OpenSSL or AWS-LC";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      packages = lib.genAttrs systems (
        system:
        lib.concatMapAttrs (
          name: release:
          let
            haproxy = nixpkgs.legacyPackages.${system}.callPackage ./haproxy.nix release;
          in
          {
            ${name} = haproxy;
            "${name}-aws-lc" = haproxy.override { withAwsLc = true; };
          }
        ) (lib.importJSON ./releases.json)
      );
    in
    {
      packages = lib.mapAttrs (_: p: p // { default = p.haproxy-otel; }) packages;
      checks = lib.mapAttrs (
        system:
        lib.mapAttrs (_: haproxy: nixpkgs.legacyPackages.${system}.callPackage ./test { inherit haproxy; })
      ) packages;
    };
}
