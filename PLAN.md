# Plan

Schrittweise Umsetzung mit Composer. Ein Schritt nach dem anderen. Nach jedem Schritt prüfen und hier abhaken.

Stand 27.12.2026: Pi-hole, TeslaMate, Paperless, Vaultwarden und Traefik (live) sind explizit umgebaut. Registry, `stacks/`-Übernahme und Betrieb fehlen noch.

## Bereits erledigt

- [x] Pi-hole Backup, explizite Compose-Datei, Update auf `2026.12.0`
- [x] TeslaMate Backup, explizite Compose-Datei, Collation-Fix, Update auf `4.6.0`
- [x] Paperless Backup, explizite Compose-Datei, Update `2.20.14` → `2.20.15` → `3.6.3`
- [x] Paperless Redis auf `redis:7.4.12`, Samba auf `dockurr/samba:4.25.4`, Duplicati auf `2.4.1.2-stable`
- [x] Vaultwarden Backup, explizite Compose-Datei, Pin `1.38.0`, kein Host-Port
- [x] Git-Repo `/home/salatmann/homelab` angelegt

## Phase A — Repo-Grundlage

### A1. Repo-Dateien

- [x] `.gitignore`, `README.md`, `AGENTS.md`, `PLAN.md` sind der Startpunkt
- [x] `docs/` nur anlegen, wenn Inventur oder Betriebsbefehle sonst unübersichtlich werden

Ergebnis: Composer kann im Repo arbeiten, ohne Secrets zu riskieren.

### A2. Arbeitskopie für Composer

- [x] Entscheiden und dokumentieren, ob Composer per SSH auf dem Server arbeitet oder einen lokalen Clone auf dem Windows-PC nutzt
- [x] Wenn Clone: Repo ohne `.env` und ohne Datenordner klonen (`C:\Users\Jan\Documents\Dev\homelab`; Compose weiter per SSH)
- [x] Zugriff prüfen: SSH, `docker compose`, optional HA-MCP

Ergebnis: Der Agent erreicht Host und Repo lokal.

## Phase B — Restliche Live-Stacks

Jeder Schritt: Backup, Änderung, Recreate, Prüfung. Live-Ordner noch nicht verschieben.

### B1. Traefik explizit machen

Ordner: `/home/salatmann/traefik`

- [x] Backup von Compose, `dynamic_conf.yml`, `acme.json`, Cloudflared-Config
- [x] `compose.yaml` mit `name: traefik`
- [x] Netzname fest `traefik_traefik-net` (bisher Compose-Key `traefik-net`)
- [x] Relative Mounts statt absoluter Host-Pfade, wo möglich
- [x] Secrets nach `.env`, besonders Tunnel-Token und ACME-Mail
- [x] Images pinnen: `traefik:3.7.16`, `cloudflare/cloudflared:2026.5.2`, Whoami auf den laufenden Digest oder ein festes Tag
- [x] Alte `docker-compose.yaml` als `*.pre-explicit` behalten
- [x] Prüfen: HTTPS für Pi-hole, Paperless, TeslaMate, Vaultwarden, HA; HTTP→HTTPS; Zertifikate

Nicht in diesem Schritt: Dashboard absichern, Cloudflared reparieren, Netz umbenennen.

### B2. Registry inventarisieren

- [x] Klären, ob die Registry noch gebraucht wird (nein: leer, seit 2020 ungenutzt)
- [x] Wenn ja: Compose-Stack mit Volume-Namen, Pin, optional ohne öffentlichen Port 5000 (entfällt)
- [x] Wenn nein: nur dokumentieren und später mit Freigabe stoppen, Volume nicht ungefragt löschen — Container 27.12.2026 entfernt, siehe `docs/registry-entfernt.md`

### B3. Verbleibende Floating Tags

- [x] TeslaMate Postgres von `postgres:17` auf die laufende Patch-Version pinnen, aktuell 17.12
- [x] Mosquitto von `eclipse-mosquitto:2` auf `2.1.4` oder die dann laufende 2.1.x pinnen (Digest `sha256:fa12172…`, Tag `2.1.4` existiert nicht auf Hub)
- [x] Recreate und Health prüfen

Kein PostgreSQL-Major-Upgrade in diesem Schritt.

## Phase C — Stacks ins Git-Repo

### C1. Stack-Ordner anlegen

- [x] `stacks/traefik`, `stacks/pihole`, `stacks/paperless`, `stacks/teslamate`, `stacks/vaultwarden`
- [x] Nur Compose, `.env.example`, nicht geheime Config wie `dynamic_conf.yml`
- [x] Daten, `.env`, `acme.json`, Keys, Backups bleiben außerhalb von Git
- [x] `.gitignore` muss das absichern (`dynamic_conf.yml`, `cloudflared/config.yml` ergänzt)

### C2. Live-Betrieb auf Repo-Pfade umstellen

Reihenfolge: zuerst unkritischere Stacks, Traefik zuletzt oder mit kurzem Wartungsfenster.

- [ ] Pro Stack Backup
- [ ] Compose-Projekt vom neuen Pfad starten, Volume-Namen unverändert
- [ ] Alten Ordner erst nach Prüfung als Backup belassen oder Daten per Bind-Mount weiterverwenden
- [ ] Pi-hole-Daten und Paperless-Consume/Export nicht verlieren
- [ ] Vaultwarden `vw-data` und Traefik `acme.json` am Zielpfad verfügbar machen

Ergebnis: `docker compose` läuft aus `/home/salatmann/homelab/stacks/<name>`.

## Phase D — Betrieb

### D1. Einheitliche Befehle

- [ ] Kurze Doku: `docker compose pull`, `up -d`, `ps`, `logs`
- [ ] Backup-Ablauf je Stack: Pi-hole-Ordner, TeslaMate `pg_dump`, Paperless Volumes plus Export, Vaultwarden `vw-data`, Traefik `acme.json`

### D2. Vaultwarden-Backup

- [ ] Regelmäßiges Backup von `vw-data` festlegen und einmal testweise wiederherstellen können
- [ ] Ablageort dokumentieren, nicht ins Git

### D3. Host-Ports

Erst nach stabilem Traefik-Betrieb, mit Nutzerfreigabe je Dienst:

- [ ] Paperless 8000 und Duplicati 8200
- [ ] TeslaMate 4000 und Grafana 3000
- [ ] Samba 445 nur wenn der Scanner den Host-Port braucht, sonst bewusst behalten
- [x] Registry 5000 (Container entfernt 27.12.2026)
- [ ] Traefik 8080

Pi-hole 53 und Traefik 80/443 bleiben.

### D4. Traefik-Härtung

- [ ] Dashboard nicht mehr mit `--api.insecure` auf 8080 veröffentlichen, oder nur LAN und mit Auth
- [ ] Middleware in Datei und Labels angleichen: LAN und VPN, falls VPN-Zugriff gewollt ist
- [ ] Cloudflared: reparieren oder bewusst deaktivieren, Token bleibt in `.env`

## Phase E — Aufräumen

- [ ] Inventarliste: gestoppte Container, ungenutzte Images, Volumes, Netze, alte Compose-Ordner
- [ ] Nur nach Freigabe löschen
- [ ] Alte `*.pre-explicit`-Dateien behalten, bis der Repo-Betrieb eine Weile stabil war

## Phase F — Optional später

- [ ] Ansible für Docker, Benutzer, Firewall, Backup-Timer
- [ ] Traefik-Netz auf einen stabilen Namen wie `proxy` umbenennen, erst wenn alle Stacks umgestellt sind
- [ ] Renovate oder manuelle Update-PRs
- [ ] Kubernetes nur bei zweitem Knoten oder Lernziel

## Arbeitsweise für Composer

1. `AGENTS.md` lesen
2. In dieser Datei den ersten offenen Punkt nehmen
3. Nur diesen Schritt umsetzen
4. Prüfen
5. Checkbox setzen
6. Stoppen und Ergebnis berichten
