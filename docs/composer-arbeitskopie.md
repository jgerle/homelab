# Arbeitskopie für Composer (Schritt A2)

Stand: 27.12.2026

## Entscheidung

**Lokaler Composer auf dem Windows-PC im LAN** mit **SSH auf den Docker-Host `service`** als Arbeits- und Ausführungsort.

| Was | Wo |
|---|---|
| Agent-Sitzung | Cursor / Grok Build, Modus **Local** (nicht Cloud) |
| Git-Repo (Doku, Plan, später `stacks/`) | `/home/salatmann/homelab` auf `192.168.5.246` |
| Live Compose-Stacks (bis Phase C) | `/home/salatmann/<stack>` auf demselben Host |
| `docker compose` | immer auf `service` per SSH |
| Home Assistant | `192.168.5.79`, optional MCP vom Windows-PC |

**Kein** Arbeiten direkt auf dem Server als Cursor-Workspace nötig. Der Agent nutzt die Shell mit `ssh salatmann@192.168.5.246`.

### Optional: Clone auf Windows

Nur sinnvoll zum Lesen, Diff oder manuelles Bearbeiten von Markdown:

```bash
git clone https://github.com/jgerle/homelab.git
cd homelab
```

Das Repo enthält keine `.env` und keine Datenordner (siehe `.gitignore`). Secrets liegen nur auf dem Server. Änderungen am Kanon entweder per SSH im Server-Clone pushen oder lokal committen und nach `origin` pushen, dann auf dem Server `git pull`.

**Primärmodell bleibt SSH auf dem Host** — so bleibt ein Pfad für Compose und Git konsistent.

## Warum nicht Cloud-Agent?

Cloud-VMs erreichen `192.168.5.0/24` und Home Assistant im LAN nicht. Ohne Tunnel/VPN ist ein Local Agent Pflicht.

## Zugriffsprüfung (27.12.2026)

### SSH (Windows → service)

- Benutzer: `salatmann@192.168.5.246`
- Key-Login ohne Passwort: OK (`BatchMode`)
- Hostname: `service`

### Docker-Host (als `salatmann`)

- `docker compose version`: v5.6.0
- Gruppe `docker`: ja
- Repo `/home/salatmann/homelab` schreibbar: ja
- `docker compose ps` in `pihole`, `paperless`, `teslamate`, `vaultwarden`, `traefik`: OK (Traefik noch `docker-compose.yaml`)

### Home Assistant (optional, Windows-PC)

- MCP `user-home-assistant`: OK (Snapshot mit Entity-States, Supervisor 2026.12.4)

## Wiederholbare Prüfung

Auf dem Docker-Host:

```bash
/home/salatmann/homelab/scripts/verify-agent-access.sh
```

Vom Windows-PC zusätzlich:

```powershell
ssh -o BatchMode=yes salatmann@192.168.5.246 /home/salatmann/homelab/scripts/verify-agent-access.sh
```

## Typische Befehle für Composer

```bash
# Stack-Status
ssh salatmann@192.168.5.246 'docker compose -f /home/salatmann/paperless/compose.yaml ps'
```

Siehe auch `AGENTS.md` und `README.md` (Abschnitt Composer).