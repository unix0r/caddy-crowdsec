# caddy-crowdsec

Offizielles Caddy-Image plus [CrowdSec-Bouncer](https://github.com/hslatman/caddy-crowdsec-bouncer).

- Gebaut bei jedem Push auf `main` und montags.
- Vor dem Hochladen laeuft `test/run.sh`: Modul vorhanden, Reverse Proxy, TLS 1.2/1.3 ja, 1.0/1.1 nein, CrowdSec sperrt eine Test-IP.
- Tags: `<caddy-version>-<build-nummer>` (eindeutig, fuer Rueckweg) und `stable` (beweglich). Kein `latest`.
- Renovate mergt Patch- und Digest-Updates selbst, wenn die Tests gruen sind. Groessere Spruenge bleiben Pull Requests.
- Lokal testen: `docker build -t caddy-test . && test/run.sh`

**Niemals einchecken:** echte Caddyfile, API-Schluessel, Tokens, interne Adressen.
`.gitignore` laesst deshalb nur die bekannten Dateien zu.
