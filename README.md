# caddy-crowdsec

Offizielles Caddy-Image plus [CrowdSec-Bouncer](https://github.com/hslatman/caddy-crowdsec-bouncer).

- Gebaut bei jedem Push auf `main` und montags, mit festen Versionen.
- Vor dem Hochladen: Modul vorhanden und Test-Konfiguration gueltig.
- Image: `ghcr.io/<owner>/<repo>:<caddy-version>-<build-nummer>`, bewusst ohne `latest`.
- Updates schlaegt Renovate als Pull Request vor (Renovate-App muss aktiviert sein).

**Niemals einchecken:** echte Caddyfile, API-Schluessel, Tokens, interne Adressen.
`.gitignore` laesst deshalb nur die bekannten Dateien zu.
