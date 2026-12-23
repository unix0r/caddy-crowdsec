#!/usr/bin/env bash
# Prueft das Image "caddy-test" von aussen: Proxy, TLS-Versionen, CrowdSec-Sperre
set -euo pipefail
cd "$(dirname "$0")"
export TEST_BOUNCER_KEY=$(openssl rand -hex 24)
dc() { docker compose -p caddytest "$@"; }
trap 'code=$?; [ $code = 0 ] || dc logs --tail 40; dc down -v >/dev/null 2>&1; exit $code' EXIT
ok() { echo "OK   $1"; }
fail() { echo "FEHLER $1"; exit 1; }

docker run --rm caddy-test caddy list-modules | grep -x http.handlers.crowdsec >/dev/null || fail "CrowdSec-Modul fehlt"
ok "CrowdSec-Modul vorhanden"

dc up -d --wait --wait-timeout 180 crowdsec
dc up -d

req() { curl -sk --max-time 5 --resolve test.localhost:18443:127.0.0.1 -H "X-Forwarded-For: $1" "${@:2}" https://test.localhost:18443/; }
status() { req "$1" -o /dev/null -w '%{http_code}' || true; }

for i in $(seq 30); do [ "$(status 198.51.100.1)" = 200 ] && break; sleep 2; done
[ "$(req 198.51.100.1)" = backend-ok ] || fail "Reverse Proxy"
ok "Reverse Proxy liefert den Testdienst"

for v in tls1_2 tls1_3; do
  out=$(openssl s_client -connect 127.0.0.1:18443 -servername test.localhost -$v </dev/null 2>&1 || true)
  grep -q "BEGIN CERTIFICATE" <<<"$out" || fail "$v geht nicht"
  ok "$v angenommen"
done
for v in tls1 tls1_1; do
  out=$(openssl s_client -connect 127.0.0.1:18443 -servername test.localhost -$v -cipher 'DEFAULT@SECLEVEL=0' </dev/null 2>&1 || true)
  grep -q "alert protocol version" <<<"$out" || fail "$v nicht vom Server abgelehnt"
  ok "$v abgelehnt"
done

dc exec -T crowdsec cscli decisions add --ip 203.0.113.7 --duration 5m >/dev/null
for i in $(seq 20); do [ "$(status 203.0.113.7)" = 403 ] && break; sleep 2; done
[ "$(status 203.0.113.7)" = 403 ] || fail "gesperrte IP kommt durch"
ok "gesperrte IP bekommt 403"
[ "$(status 198.51.100.1)" = 200 ] || fail "nicht gesperrte IP ausgesperrt"
ok "andere IP kommt weiter durch"
