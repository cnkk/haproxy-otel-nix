{
  lib,
  aws-lc,
  callPackage,
  fetchFromGitHub,
  fetchurl,
  haproxy,
  openssl,
  pkg-config,
  sha256,
  version,
  withAwsLc ? false,
}:

let
  haproxy-opentelemetry = fetchFromGitHub {
    owner = "haproxytech";
    repo = "haproxy-opentelemetry";
    tag = "v2.3.0";
    hash = "sha256-Mtm/GVaov+GgpvJJGdlOn84YBDdwN9048d/nebJ6ERk=";
  };

  opentelemetry-c-wrapper = callPackage ./opentelemetry-c-wrapper.nix {
    openssl =
      if withAwsLc then
        aws-lc.override {
          withOpenSSLShim = true;
          symbolPrefix = null;
        }
      else
        openssl;
  };
in
(haproxy.override { sslLibrary = if withAwsLc then "aws-lc" else "openssl"; }).overrideAttrs (old: {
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

  passthru = old.passthru // {
    inherit withAwsLc;
  };
})
