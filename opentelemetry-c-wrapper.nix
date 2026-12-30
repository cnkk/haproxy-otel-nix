{
  lib,
  stdenv,
  cmake,
  curlMinimal,
  fetchFromGitHub,
  grpc,
  nlohmann_json,
  openssl,
  opentelemetry-cpp,
  pkg-config,
  rapidyaml,
}:

let
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "haproxytech";
    repo = "opentelemetry-c-wrapper";
    tag = "v${version}";
    hash = "sha256-lJlSWsP6x7iGIwlK4w2NdWVdutp47lPB4AKoh2vrxzc=";
  };

  sdk =
    (opentelemetry-cpp.override {
      curl = curlMinimal.override {
        inherit openssl;
        c-aresSupport = true;
        gssSupport = false;
        scpSupport = false;
      };
      grpc = grpc.override { inherit openssl; };
      enableElasticSearch = true;
      enableGrpc = true;
      enableHttp = true;
      enableZipkin = true;
    }).overrideAttrs
      (old: {
        postPatch = ''
          for patch in ${src}/scripts/build/*-opentelemetry-cpp-*.patch; do
            patch -p1 < $patch
          done
        '';
        cmakeFlags = old.cmakeFlags ++ [
          (lib.cmakeBool "OTELCPP_WITH_ABI_VERSION_1" false)
          (lib.cmakeBool "OTELCPP_WITH_ABI_VERSION_2" true)
          (lib.cmakeBool "OTELCPP_WITH_ASYNC_EXPORT_PREVIEW" true)
          (lib.cmakeBool "OTELCPP_WITH_METRICS_EXEMPLAR_PREVIEW" true)
          (lib.cmakeBool "OTELCPP_WITH_OTLP_FILE" true)
          (lib.cmakeBool "OTELCPP_WITH_OTLP_HTTP_COMPRESSION" true)
          (lib.cmakeBool "OTELCPP_WITH_THREAD_INSTRUMENTATION_PREVIEW" true)
        ];
      });
in
stdenv.mkDerivation {
  pname = "opentelemetry-c-wrapper";
  inherit version src;

  outputs = [
    "out"
    "dev"
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "CMAKE_CXX_STANDARD 17" "CMAKE_CXX_STANDARD 20" \
      --replace-fail "COMMAND date" "COMMAND date --date=@$SOURCE_DATE_EPOCH"
  '';

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    nlohmann_json
    rapidyaml
    sdk
  ];

  meta = {
    description = "C wrapper for the OpenTelemetry C++ SDK";
    homepage = "https://github.com/haproxytech/opentelemetry-c-wrapper";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
