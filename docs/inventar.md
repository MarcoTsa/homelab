# Inventar und IP-Plan

[Übersicht](../README.md) · [Netzwerk](netzwerk.md) · [Proxmox](dienste/proxmox.md)

Stand: 06.12.2026, live geprüft.

## Netzwerkparameter

| Parameter | Wert |
|---|---|
| LAN | `192.168.128.0/23` (Maske `255.255.254.0`) |
| Adressbereich | `192.168.128.1` – `192.168.129.254`, Broadcast `192.168.129.255` |
| Gateway | `192.168.128.1` (Proximus Internet Box) |
| DHCP-Pool | bis ca. `192.168.129.180` (genauer Bereich: siehe [Offene Punkte](offene-punkte.md)) |
| DNS für Clients | AdGuard Home `192.168.129.210` |
| Statische Infrastruktur | `192.168.129.200` – `.212` (außerhalb des Pools) |

> **Wichtig:** Das Netz ist ein **/23**. Wer beim Neuaufbau `/24` einträgt, erreicht Geräte in `192.168.128.x` nicht mehr direkt (genau dieser Fehler war bis 06.12.2026 auf Host und Containern eingestellt, siehe [Historie](historie.md)).

## IP-Plan

| IP | Name / Domain | System | Typ |
|---|---|---|---|
| `192.168.128.1` | – | Proximus Internet Box | Router |
| `192.168.129.100` | – | Brother MFP | Drucker/Scanner |
| `192.168.129.124` | `qnap.tsapanos.com` (via nginx) | QNAP TS-431P | NAS |
| `192.168.129.200` | `node1`, `pve.tsapanos.com`, `proxmox.tsapanos.com` (via nginx) | Proxmox VE | Host |
| `192.168.129.208` | `denode.tsapanos.com` | DeNode | VM 101 |
| `192.168.129.209` | – | **frei** (früher TrueNAS) | – |
| `192.168.129.210` | `adguard.tsapanos.com` (via nginx) | AdGuard Home | CT 102 |
| `192.168.129.211` | `nginx.tsapanos.com` | nginx | CT 103 |
| `192.168.129.212` | – | Tailscale-Router | CT 104 |

Die Namen `*.tsapanos.com` sind **lokale DNS-Rewrites in AdGuard**, keine öffentlichen DNS-Einträge. Details: [AdGuard](dienste/adguard.md), [nginx](dienste/nginx.md).

## Hardware

### Proxmox-Host

| Komponente | Wert |
|---|---|
| CPU | Intel N100, 4 Kerne / 4 Threads, bis 3,4 GHz |
| RAM | 12 GB LPDDR5 (4 × 3 GB, **verlötet, nicht aufrüstbar**), ~11 GiB nutzbar |
| Systemdisk | Crucial P1 500 GB NVMe (`CT500P1SSD8`) |
| Netzwerk | 2 × LAN (`nic0` aktiv an `vmbr0`, `nic1` frei), WLAN ungenutzt |

### QNAP

| Komponente | Wert |
|---|---|
| Modell | QNAP TS-431P, 4 Bays |
| Platten | 4 × 6 TB WD Blue |
| Nutzbar | ca. 22 TB laut NFS-Client |

### Lose Datenträger (Inventur Oktober 2026, nicht im Einsatz)

| Anzahl | Typ | Kapazität |
|---:|---|---|
| 3 | 3,5″ HDD | 6 TB (WD Blue / WD60EZRZ, WD60EZAZ) |
| 3 | 3,5″ HDD | 5 TB (WD SE WD5001F9YZ, Seagate ST5000DM003, Seagate BarraCuda) |
| 2 | 3,5″ HDD | 4 TB (WD Red WD40EFRX, Seagate BarraCuda) |
| 1 | 3,5″ HDD | 500 GB (WD Caviar Blue) |
| 5 | M.2 **SATA** SSD | 250 GB |
| 3 | M.2 NVMe SSD | 2 × 1 TB, 1 × 2 TB |
| 7 | 2,5″ SATA SSD | 2 × 500 GB, 1 × 250 GB, 2 × 1 TB, 2 × 2 TB |
| 2 | 2,5″ HDD/SSHD | 500 GB / 250 GB |

Die HDDs liefen bis Oktober 2026 per USB an der TrueNAS-VM (siehe [Historie](historie.md)). Für eine Wiederverwendung fehlen SATA-Anschlüsse bzw. ein Gehäuse. Vor jeder Nutzung SMART-Werte prüfen.

## Gäste auf Proxmox

| ID | Typ | Name | OS | vCPU | RAM | Swap | Disk | Autostart |
|---|---|---|---|---:|---:|---:|---:|---|
| 101 | VM | DeNode | Ubuntu 26.04 LTS | 4 | 4 GiB | – | 32 GB | ja, `up=60` |
| 102 | LXC | adguard | Debian 13 | 1 | 512 MiB | 512 MiB | 8 GB | ja |
| 103 | LXC | nginx | Debian 13 | 1 | 512 MiB | 512 MiB | 8 GB | ja |
| 104 | LXC | tailscale-router | Debian 13 | 1 | 512 MiB | 512 MiB | 6 GB | ja |

Alle LXC sind **unprivileged** mit `nesting=1`; CT 104 hat zusätzlich `/dev/net/tun`. Alle Gastdisks liegen auf `local-lvm`.

**RAM-Bilanz:** zugewiesen 5,5 GiB von ~11 GiB; im Betrieb belegt ca. 5,7 GiB inkl. Host. Platz für eine weitere VM mit 2–4 GiB.

## Arbeitsplatz

Siehe [Offene Punkte](offene-punkte.md) – ob der Arbeitsplatz (Dualboot CachyOS / Windows 11) hier dokumentiert wird, ist noch offen.
