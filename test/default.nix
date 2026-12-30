{
  runCommand,
  curl,
  haproxy,
  openssl,
  opentelemetry-collector,
}:

runCommand "${haproxy.name}-test"
  {
    nativeBuildInputs = [
      curl
      haproxy
      openssl
      opentelemetry-collector
    ];
  }
  ''
    haproxy -vv | tee version
    grep "^Running on .* : ${if haproxy.withAwsLc then "AWS-LC" else "OpenSSL"}" version

    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -noenc \
      -subj /CN=localhost -addext subjectAltName=DNS:localhost \
      -keyout key.pem -out cert.pem
    cat cert.pem key.pem > haproxy.pem
    cp ${./otel.cfg} otel.cfg
    substitute ${./otel.yml} otel.yml --replace-fail cert.pem $PWD/cert.pem
    curl="curl --silent --show-error --cacert cert.pem --retry 30 --retry-delay 1 --retry-connrefused"

    otelcol --config ${./collector.yml} &
    $curl "https://localhost:[4317-4318]"
    haproxy -W -f ${./haproxy.cfg} &
    traceparent=$($curl --fail https://localhost:8443)
    kill -USR1 $!
    wait $!

    trace=$(cut -d - -f 2 <<< "$traceparent")
    for protocol in grpc http; do
      timeout 30 sh -c "until grep '\"traceId\":\"$trace\"' $protocol.json; do sleep 1; done"
    done
    kill %otelcol
    wait %otelcol
    touch $out
  ''
