# Arbeitskopie für Composer (Schritt A2)

Stand: 27.12.2026

## Entscheidung

**Lokaler Composer auf dem Windows-PC im LAN** mit **SSH auf den Docker-Host `service`** als Arbeits- und Ausführungsort.

| Was | Wo |
|---|---|
| Agent-Sitzung | Cursor / Grok Build, Modus **Local** (nicht Cloud) |
| Cursor-Workspace / Git (Doku, Plan, später `stacks/`) | `C:\Users\Jan\Documents\Dev\homelab` |
| Server-Clone (Spiegel) | `/home/salatmann/homelab` auf `192.168.5.246` |
| Live Compose-Stacks (bis Phase C) | `/home/salatmann/<stack>` auf demselben Host |
| `docker compose` | immer auf `service` per SSH |
| Home Assistant | `192.168.5.79`, optional MCP vom Windows-PC |

Repo-Änderungen: lokal committen und nach `origin` pushen; **danach immer** auf dem Host pullen:

```powershell
git push origin main
ssh salatmann@192.168.5.246 git -C /home/salatmann/homelab pull --ff-only origin main
```

Keine `.env` und keine Datenordner im Git (siehe `.gitignore`).

### Clone auf Windows (aktiv)

```powershell
git clone https://github.com/jgerle/homelab.git C:\Users\Jan\Documents\Dev\homelab
```

Compose und Stack-Daten bleiben auf dem Server; der Agent nutzt weiter `ssh salatmann@192.168.5.246` für Docker-Befehle.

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