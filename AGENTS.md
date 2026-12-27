# AGENTS.md

Anweisungen für Composer und andere Coding-Agenten in diesem Homelab.

## Auftrag

Dieses Repo soll die Docker-Stacks auf Host `service` wartbar machen: Git, explizite Compose-Dateien, gepinnte Tags, Secrets außerhalb von Git. Arbeite den Plan in `PLAN.md` schrittweise ab. Standard ist immer nur der nächste offene Schritt.

## Wo die Arbeit läuft

- Nur ein **lokaler** Agent auf dem Windows-PC im LAN.
- Cloud-Agenten erreichen `192.168.5.246` und `192.168.5.79` nicht.
- SSH: `salatmann@192.168.5.246`
- Home Assistant: `192.168.5.79`, MCP falls verbunden
- **Cursor-Workspace (dieses Repo):** `C:\Users\Jan\Documents\Dev\homelab` — Doku und Plan hier bearbeiten, per Git mit `origin` synchronisieren.
- Server-Clone (Spiegel): `/home/salatmann/homelab` auf `service` — **nach jedem erfolgreichen `git push` vom PC sofort** auf dem Host `git pull` ausführen (siehe unten).
- Live-Stacks heute noch unter `/home/salatmann/<stack>`

**Arbeitsmodell (A2):** Repo-Dateien im **lokalen Clone**; **`docker compose`** und Live-Stack-Ordner weiterhin per **SSH** auf dem Docker-Host.

Details und Zugriffsprüfung: `docs/composer-arbeitskopie.md`, Skript `scripts/verify-agent-access.sh`.

Solange die Stacks nicht ins Repo verschoben sind, Compose-Änderungen am Live-Ordner machen und die Dateien erst im vorgesehenen Plan-Schritt nach `stacks/` übernehmen.

## Harte Regeln

- Keine Secrets ausgeben, committen oder in Markdown schreiben. Dazu gehören Passwörter, Tokens, Keys, `.env`, `acme.json`, `paperless_id_rsa`, Cloudflare-Token.
- `.env` immer Mode `600`.
- Bestehende Docker-Volume- und Netznamen behalten, außer ein Plan-Schritt sagt ausdrücklich etwas anderes.
- Traefik-Netz bleibt `traefik_traefik-net`, bis Traefik umgebaut ist.
- Pi-hole behält `192.168.5.246:53`. Traefik behält 80/443.
- Vor Recreate oder Update: Backup.
- Kein Kubernetes, kein Watchtower, kein automatisches `latest`.
- Image-Tags pinnen. Redis bei Paperless bleibt `redis:7.4.12`, nicht `redis:latest`.
- Vaultwarden bleibt ohne IP-Whitelist und ohne Host-Port, solange der Nutzer nichts anderes sagt.
- Paperless und TeslaMate bleiben per Traefik auf LAN/VPN beschränkt.
- Nach jeder Änderung prüfen: Containerstatus, Logs, HTTP/DNS soweit relevant.
- Git-Commit nur, wenn der Nutzer das verlangt.
- Nach **jedem** erfolgreichen `git push` zu `origin` auf dem PC den Server-Clone aktualisieren (Pflicht, nicht optional):

  ```text
  ssh salatmann@192.168.5.246 git -C /home/salatmann/homelab pull --ff-only origin main
  ```

  Schlägt der Pull fehl (Konflikt, lokale Änderungen auf dem Server), Konflikt auflösen; keine parallelen Doku-Edits nur auf dem Server.
- Nicht den ganzen Plan auf einmal umsetzen.

## Compose-Konvention

Jeder Stack:

```yaml
name: <stack>
```

- Datei heißt `compose.yaml`
- Netze und Volumes mit festem `name:`
- externe Netze als `external: true`
- `container_name` setzen, wo er zur Wartung hilft
- Hostnamen, Ports und Secrets über `.env`
- `.env.example` ohne echte Geheimnisse

## Prüfung nach einem Schritt

1. `docker compose ps` im Stack-Ordner
2. betroffene Logs
3. fachlicher Check (DNS, HTTPS-Host, Login-Seite, Health)
4. Volume-Namen unverändert, falls Daten übernommen wurden
5. `PLAN.md` erst nach erfolgreicher Prüfung abhaken

## Was der Agent nicht tun soll

- Stacks verschieben, bevor Traefik und die Registry im Plan dran sind und der Nutzer den Schritt freigibt
- Traefik-Netz umbenennen, solange andere Stacks noch `traefik_traefik-net` nutzen
- PostgreSQL-Major-Upgrade ohne eigenen Backup- und Restore-Schritt
- Offene Host-Ports schließen, bevor der jeweilige Plan-Schritt das vorsieht
- Aufräumen von Volumes ohne Inventarliste und ohne Nutzerfreigabe