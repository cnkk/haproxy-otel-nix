{
  description = "HAProxy with OpenTelemetry, latest stable and LTS, with OpenSSL or AWS-LC";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      packages = lib.concatMapAttrs (
        name: release:
        let
          haproxy = pkgs.callPackage ./haproxy.nix release;
        in
        {
          ${name} = haproxy;
          "${name}-aws-lc" = haproxy.override { withAwsLc = true; };
        }
      ) (lib.importJSON ./releases.json);
    in
    {
      packages.${system} = packages // {
        default = packages.haproxy-otel;
      };
      checks.${system} = lib.mapAttrs (_: haproxy: pkgs.callPackage ./test { inherit haproxy; }) packages;
    };
}
