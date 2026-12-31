# haproxy-otel-nix

HAProxy with the [OpenTelemetry filter](https://github.com/haproxytech/haproxy-opentelemetry) for
x86_64-linux and aarch64-linux: the latest stable and the latest LTS release, with OpenSSL or
[AWS-LC](https://github.com/aws/aws-lc).

| | Stable | LTS |
|---|---|---|
| OpenSSL | `haproxy-otel` | `haproxy-lts-otel` |
| AWS-LC | `haproxy-otel-aws-lc` | `haproxy-lts-otel-aws-lc` |

## NixOS

```nix
{
  inputs.haproxy.url = "github:cnkk/haproxy-otel-nix";

  # in the host's configuration
  services.haproxy.package = inputs.haproxy.packages.x86_64-linux.haproxy-otel;
  nix.settings = {
    substituters = [ "https://haproxy.cachix.org" ];
    trusted-public-keys = [ "haproxy.cachix.org-1:vun7VnupiuB+12hNOY0TlsDZNfGgnw7Yq0qs0yCWp5g=" ];
  };
}
```

On ARM, replace `x86_64-linux` with `aarch64-linux`.

The cache has finished builds of all four packages. Activate it in a rebuild of its own first, otherwise
they get compiled. The same happens with `inputs.haproxy.inputs.nixpkgs.follows`, because the cache
only has builds for the nixpkgs version pinned here.

## Configuration

[test/](test) has a working configuration that exports over OTLP/gRPC and OTLP/HTTP.

HAProxy 3.5 moves into an empty chroot whenever it can. The exporters then find neither CA
certificates nor DNS settings, and no data arrives. For TLS, or a collector given by hostname, add
this and use absolute paths in the YAML file:

```
global
    chroot /
```

## Updates

[update-haproxy.sh](update-haproxy.sh) and `nix flake update` run every day. If that changes the
packages, they are built, tested and committed to `main`. The OpenTelemetry sources are updated by
hand.

The LTS packages switch to a new LTS branch as soon as it is released, for example from 3.4 to 3.6.
