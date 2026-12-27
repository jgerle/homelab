# homelab

Dokumentation und später Infrastructure-as-Code für das Heimnetz und den Docker-Host.

Arbeitsstand: 27.12.2026. Die laufenden Compose-Stacks liegen noch in den Dienstordnern unter `/home/salatmann`. Dieses Repo enthält bisher Doku und den Umsetzungsplan.

## Netzwerk

- UniFi USG, AP und Switch
- LAN: `192.168.5.0/24`
- Gateway: `192.168.5.1`
- DNS: `192.168.5.246` (Pi-hole)
- VPN: `192.168.6.0/24` (UniFi L2TP)

Weitere Geräte, die Traefik per Datei-Konfiguration erreicht:

| Name | Adresse | Traefik-Host |
|---|---|---|
| UniFi Controller | `192.168.5.80:8443` | `ctrl.ah10.gerle.net` |
| Home Assistant | `192.168.5.79:8123` | `hass.ah10.gerle.net` |
| DTU | `192.168.5.166:80` | `dtu.ah10.gerle.net` |

## Hosts

### Docker-Host `service` — `192.168.5.246`

- Ubuntu 22.04, Benutzer `salatmann` (Docker-Gruppe)
- SSH intern mit lokalem Key
- 4 Kerne, 7.8 GiB RAM
- Traefik ist der HTTPS-Einstieg auf Port 80/443
- Home Assistant bleibt auf dem eigenen Gerät und wird hier nur per Traefik weitergeleitet

Aktive Stacks:

| Stack | Ordner heute | Zweck | Erreichbarkeit |
|---|---|---|---|
| traefik | `/home/salatmann/traefik` | Reverse Proxy, Cloudflared, Whoami | 80/443 öffentlich über den Host |
| pihole | `/home/salatmann/pihole` | DNS, Port 53 hostgebunden | LAN |
| paperless | `/home/salatmann/paperless` | Dokumente; App, Redis, Samba, Duplicati | nur LAN und VPN |
| teslamate | `/home/salatmann/teslamate` | Tesla-Daten; App, Postgres, Grafana, Mosquitto | nur LAN und VPN |
| vaultwarden | `/home/salatmann/vaultwarden` | Passwortsafe | aus dem Internet, bis eine bessere iPhone-Lösung da ist |
| registry | kein Compose | lokale Registry | Port 5000 auf allen Interfaces |

### Home Assistant — `192.168.5.79`

Home Assistant OS mit HA, MQTT und TasmoAdmin. Steuerung zusätzlich über MCP. Gehört nicht zum Docker-Umbau auf `service`.

## Dienste im Detail

### Traefik

- Image `traefik:3.7.16`, Cloudflared `2026.5.2`, Whoami ungepinnt
- Compose noch `docker-compose.yaml`, Netz intern `traefik-net`, Docker-Name `traefik_traefik-net`
- Datei-Konfiguration: `dynamic_conf.yml`
- Zertifikate: `acme.json` (nicht ins Git)
- Dashboard/API auf Port 8080 mit `--api.insecure`
- Cloudflared ist eingerichtet, funktioniert laut Betrieb aber nicht zuverlässig
- Middleware `ah10-ipwhitelist`: in `dynamic_conf.yml` nur `192.168.5.0/24`; in der Compose-Label-Definition zusätzlich VPN `192.168.6.0/24`

### Pi-hole

- Image `pihole/pihole:2026.12.0`
- Compose explizit, `.env` vorhanden
- DNS gebunden an `192.168.5.246:53`
- Daten: `etc-pihole`, `etc-dnsmasq.d`
- UI über Traefik, LAN-Whitelist

### Paperless

- App `ghcr.io/paperless-ngx/paperless-ngx:3.6.3`
- Redis `redis:7.4.12`, Container `paperless-redis`
- Samba `dockurr/samba:4.25.4`, Port 445
- Duplicati `duplicati/duplicati:2.4.1.2-stable`, Port 8200
- SQLite in Volume `paperless_data`, Dateien in `paperless_media`
- Consume-Share für den Scanner, Export-Ordner lokal
- UI über Traefik, LAN-Whitelist
- Host-Ports 8000, 8200 und 445 sind noch veröffentlicht

### TeslaMate

- App und Grafana `4.6.0`
- Postgres `postgres:17` (laufend 17.12), Volume `teslamate_teslamate-db`
- Mosquitto `eclipse-mosquitto:2` (laufend 2.1.4)
- Collation der Datenbank auf 2.41 gebracht
- UI und Grafana über Traefik, LAN-Whitelist
- Host-Ports 4000 und 3000 sind noch veröffentlicht

### Vaultwarden

- Image `vaultwarden/server:1.38.0`
- Daten als Bind-Mount `vw-data` (SQLite, `rsa_key.pem`)
- Kein Host-Port mehr, nur Traefik
- Keine IP-Whitelist, weil der Safe vom iPhone aus dem Internet erreichbar sein soll
- Noch kein eigenes Backup außer dem einmaligen Umbau-Archiv

### Registry

- Container `registry`, Image `registry:2` über alte Image-ID
- Volume ohne sprechenden Namen
- Kein Compose-Projekt

## Zielbild

Git plus Docker Compose, ein Stack-Ordner pro Dienst. Kubernetes auf diesem Einzelhost nicht als erster Schritt.

```
homelab/
  README.md
  AGENTS.md
  PLAN.md
  stacks/
    traefik/
    pihole/
    paperless/
    teslamate/
    vaultwarden/
    registry/          # nur falls die Registry bleiben soll
```

Pro Stack:

- `compose.yaml` mit `name:`, festen Netz- und Volume-Namen
- gepinnte Image-Tags
- `.env.example` im Git, echte `.env` nur auf dem Server
- relative Bind-Mounts
- Traefik-Netz vorerst weiter `traefik_traefik-net`, bis Traefik selbst umgebaut ist

## Composer (Local Agent)

- Sitzung nur als **lokaler** Agent auf dem Windows-PC im LAN, nicht als Cloud-Agent.
- Kanonisches Repo und `docker compose` über **SSH** auf `salatmann@192.168.5.246`.
- Arbeits- und Live-Pfade: Repo `/home/salatmann/homelab`, Stacks weiter `/home/salatmann/<stack>` bis Phase C.
- Optional: `git clone https://github.com/jgerle/homelab.git` auf dem PC — ohne `.env` und ohne Daten (siehe `.gitignore`).
- Zugriff erneut prüfen: `scripts/verify-agent-access.sh` auf dem Host oder per SSH vom PC.
- Home Assistant optional über MCP vom PC (`192.168.5.79`).

Ausführlich: `docs/composer-arbeitskopie.md`.

## Was an Infrastruktur noch fehlt

1. Die Stacks liegen noch nicht in `stacks/` in diesem Repo; Live-Daten bleiben in `/home/salatmann/<stack>`.
2. Repo-Dateien `.gitignore`, `AGENTS.md`, `PLAN.md` noch nicht committed (lokal auf dem Host vorhanden).
3. Traefik ist der letzte aktive Compose-Stack ohne explizite Namen und ohne `.env`. Der Tunnel-Token steht noch in der Compose-Datei.
4. Die Registry läuft ohne Compose.
5. Einheitliche Betriebsbefehle fehlen: Backup, Pull, Up, Logs, Healthcheck.
6. Vaultwarden hat keine laufende Backup-Routine.
7. Mehrere Dienste veröffentlichen Host-Ports zusätzlich zu Traefik.
8. Das Traefik-Dashboard auf 8080 ist ohne Auth erreichbar.
9. Alte Compose-Projekte, ungenutzte Images, Volumes und Netze sind noch nicht inventarisiert und aufgeräumt.
10. Floating Tags gibt es noch bei `postgres:17`, `eclipse-mosquitto:2` und `traefik/whoami`.
11. Optional später: Ansible für Host-Pakete, Firewall und Backup-Timer. Nicht Teil der ersten Compose-Schritte.

## Betriebshinweise

- Vor jedem Stack-Umbau Backup anlegen.
- Volume- und Netznamen bestehender Daten nicht ändern, sonst startet ein leerer Stack.
- Nach Traefik-Umbau DNS, HTTPS und die LAN-Whitelist prüfen.
- Pi-hole Port 53 und Traefik 80/443 müssen unverändert bleiben.
- Secrets niemals in README, PLAN, AGENTS oder Git schreiben.

Siehe `PLAN.md` für die Reihenfolge und `AGENTS.md` für die Arbeitsregeln.
