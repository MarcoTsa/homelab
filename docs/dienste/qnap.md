# QNAP TS-431P

[Übersicht](../../README.md) · [DeNode](denode.md)

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| IP | `192.168.129.124` (feste Adresse / Reservierung) |
| Platten | 4 × 6 TB WD Blue |
| Nutzbar | ca. 22 TB (RAID-Level siehe [Offene Punkte](../offene-punkte.md)) |
| WebUI | `https://qnap.tsapanos.com` (über nginx) |

## NFS-Exporte

| Export | Erlaubt für | Zweck |
|---|---|---|
| `/QNAP` | nur `192.168.129.208` | DeNode-Speicher (NFSv4.1) |
| `/Public` | **alle** (`*`) | Standardfreigabe der QNAP – prüfen, ob nötig |

Belegung `/QNAP` am 06.12.2026: 521 GB von 22 TB (3 %).

> Ein RAID ersetzt kein Backup. Für die DeNode-Daten gibt es bewusst keine Sicherung (sie sind im DeNet-Netzwerk repliziert).
