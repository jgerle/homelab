# stacks/

Compose-Vorlagen für die Dienste auf Docker-Host `service` (`192.168.5.246`).

Stand Phase **C1**: Dateien spiegeln die **laufenden** Stacks unter `/home/salatmann/<name>`. Der Betrieb startet dort weiter; Umstellung auf Pfade in diesem Repo folgt in **C2**.

Pro Ordner:

- `compose.yaml` — gepinnte Images, feste Volume- und Netznamen
- `.env.example` — Variablennamen ohne echte Geheimnisse; auf dem Server `.env` (mode `600`) anlegen

**Nicht** ins Git (siehe `.gitignore`): `.env`, `acme.json`, `dynamic_conf.yml`, Datenordner, Backups, Keys.

Traefik: `dynamic_conf.yml` und `cloudflared/config.yml` bleiben auf dem Host im Live-Ordner.