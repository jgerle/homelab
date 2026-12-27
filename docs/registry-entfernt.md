# Docker Registry (entfernt)

Stand: 27.12.2026

## Entscheidung

Die lokale Registry auf `service` wurde **nicht genutzt**:

- Katalog leer (`/v2/_catalog` → keine Repositories)
- Keine Images mit `192.168.5.246:5000` auf dem Host
- Container seit Juni 2020 ohne erkennbare Pull/Push-Aktivität

## Durchgeführt

- Container `registry` gestoppt und entfernt
- Port **5000** ist nicht mehr belegt

## Daten-Volume (noch vorhanden)

Das anonyme Docker-Volume wurde **bewusst nicht** gelöscht (leer, aber reversibel):

- Name: `02d806cd8f47a98d25dcc2a1ab7373c51b15a8336d95580ab759e9f1115111cb`
- Pfad: `/var/lib/docker/volumes/02d806cd8f47a98d25dcc2a1ab7373c51b15a8336d95580ab759e9f1115111cb/_data`

Optional später entfernen, wenn du sicher bist:

```bash
docker volume rm 02d806cd8f47a98d25dcc2a1ab7373c51b15a8336d95580ab759e9f1115111cb
```

Optional ungenutztes Image `registry:2` (Digest `registry@sha256:7d081088e4bfd…`) mit `docker image rm` löschen, falls noch vorhanden.