# Homelab

Mein selbst betriebenes Homelab: ein **Intel-N100-Mini-PC mit Proxmox VE**, darauf eine VM für einen **DeNet-Datakeeper (DeNode)** und drei schlanke LXC-Container für **AdGuard Home**, **nginx** (Reverse Proxy mit Let's-Encrypt-Wildcard-Zertifikat) und einen **Tailscale Subnet Router**. Als Speicher dient eine **QNAP TS-431P** per NFS.

Die Doku dient mir als Betriebshandbuch und Wiederaufbauhilfe und soll anderen als Inspiration dienen.

**Stand: 6. Dezember 2026** – per Live-Audit auf allen Systemen geprüft (Skripte unter [`scripts/`](scripts/)).

## Architektur

```mermaid
flowchart TD
    Internet((Internet)) -->|"nur TCP 55050"| Router["Proximus Internet Box<br/>192.168.128.1"]
    TSNet((Tailnet)) -.->|"WireGuard"| TS
    Router --- LAN["LAN 192.168.128.0/23"]
    LAN --- PVE["Proxmox VE · node1<br/>192.168.129.200"]
    LAN --- QNAP["QNAP TS-431P<br/>192.168.129.124"]
    LAN --- Brother["Brother MFP<br/>192.168.129.100"]
    PVE --> DN["VM 101 · DeNode<br/>.208"]
    PVE --> AG["CT 102 · AdGuard Home<br/>.210"]
    PVE --> NX["CT 103 · nginx<br/>.211"]
    PVE --> TS["CT 104 · Tailscale-Router<br/>.212"]
    QNAP -->|"NFSv4.1 /QNAP"| DN
    NX -->|"HTTPS-Proxy"| PVE
    NX -->|"HTTPS-Proxy"| QNAP
    NX -->|"HTTP-Proxy"| AG
```

## Auf einen Blick

| System | IP | Plattform | Aufgabe |
|---|---|---|---|
| Proximus Internet Box | `192.168.128.1` | Router | Gateway, DHCP, Portweiterleitung 55050 |
| Proxmox VE 9.3 (`node1`) | `192.168.129.200` | Intel N100, 12 GB RAM, 500 GB NVMe | Hypervisor |
| DeNode | `192.168.129.208` | VM 101, Ubuntu 26.04 LTS | DeNet-Datakeeper (systemd, ohne Docker) |
| AdGuard Home | `192.168.129.210` | CT 102, Debian 13 | DNS-Filter + lokale Namen |
| nginx | `192.168.129.211` | CT 103, Debian 13 | Reverse Proxy, HTTPS |
| Tailscale-Router | `192.168.129.212` | CT 104, Debian 13 | Fernzugriff aufs ganze LAN |
| QNAP TS-431P | `192.168.129.124` | NAS, 4 × 6 TB | NFS-Speicher für DeNode |
| Brother MFP | `192.168.129.100` | Drucker/Scanner | Druck, Scan |

## Inhalt

| Thema | Seite |
|---|---|
| Hardware, Gäste, IP-Plan | [Inventar](docs/inventar.md) |
| LAN, Router, DNS, HTTPS, Fernzugriff | [Netzwerk](docs/netzwerk.md) |
| SSH, Firewalls, Härtung | [Sicherheit](docs/sicherheit.md) |
| Updates, Prüfbefehle, Audit | [Betrieb](docs/betrieb.md) |
| Backups und Wiederaufbau | [Backup und Wiederaufbau](docs/backup-und-wiederaufbau.md) |
| Was ist noch offen? | [Offene Punkte](docs/offene-punkte.md) |
| Was hat sich wann geändert (inkl. TrueNAS)? | [Historie](docs/historie.md) |

**Dienste:** [Proxmox](docs/dienste/proxmox.md) · [DeNode](docs/dienste/denode.md) · [AdGuard Home](docs/dienste/adguard.md) · [nginx](docs/dienste/nginx.md) · [Tailscale](docs/dienste/tailscale.md) · [QNAP](docs/dienste/qnap.md) · [Brother](docs/dienste/brother.md)

## Grundsätze

- **Ein Dienst pro VM/LXC.** Container für kleine Infrastrukturdienste, VM für DeNode.
- **Kleine Angriffsfläche.** Einzige Portweiterleitung im Router ist TCP 55050 zu DeNode. Alles andere nur im LAN oder über Tailscale.
- **Selbst gebaut statt Klickoberfläche.** nginx wird von Hand konfiguriert (kein Nginx Proxy Manager), DeNode läuft als Binary mit systemd (kein Docker).
- **Kostenlos und sparsam.** Der N100 hat nur ~11 GiB nutzbaren RAM; neue Dienste müssen sich das teilen.
- **Keine Geheimnisse im Repo.** Private LAN-Adressen stehen bewusst drin. Passwörter, Lizenzschlüssel, API-Tokens, private Schlüssel und die öffentliche WAN-IP nicht.

> Die privaten Adressen gelten für dieses Netz. Wer etwas übernimmt, passt sie an das eigene Netz an.
