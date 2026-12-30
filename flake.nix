{
  description = "HAProxy with OpenTelemetry, latest stable and LTS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      packages = lib.mapAttrs (_: release: pkgs.callPackage ./haproxy.nix release) (
        lib.importJSON ./releases.json
      );
    in
    {
      packages.${system} = packages // {
        default = packages.haproxy-otel;
      };
    };
}
