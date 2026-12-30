{
  lib,
  callPackage,
  fetchFromGitHub,
  fetchurl,
  haproxy,
  pkg-config,
  sha256,
  version,
}:

let
  haproxy-opentelemetry = fetchFromGitHub {
    owner = "haproxytech";
    repo = "haproxy-opentelemetry";
    tag = "v2.3.0";
    hash = "sha256-Mtm/GVaov+GgpvJJGdlOn84YBDdwN9048d/nebJ6ERk=";
  };

  opentelemetry-c-wrapper = callPackage ./opentelemetry-c-wrapper.nix { };
in
haproxy.overrideAttrs (old: {
  inherit version;
  src = fetchurl {
    url = "https://www.haproxy.org/download/${lib.versions.majorMinor version}/src/haproxy-${version}.tar.gz";
    inherit sha256;
  };
  patches = [ ];

  nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [ pkg-config ];
  buildInputs = old.buildInputs ++ [ opentelemetry-c-wrapper ];
  postPatch = ''
    cp -r --no-preserve=mode ${haproxy-opentelemetry} opentelemetry
  '';
  buildFlags = old.buildFlags ++ [ "EXTRA_MAKE=opentelemetry" ];
})
