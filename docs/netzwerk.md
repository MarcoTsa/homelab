# Netzwerk, DNS, HTTPS und Fernzugriff

[Übersicht](../README.md) · [Inventar](inventar.md) · [Sicherheit](sicherheit.md)

## Router (Proximus Internet Box)

| Einstellung | Wert | Stand |
|---|---|---|
| Firewall | Medium | Audit 17.08.2026 |
| DMZ | aus | 17.08.2026 |
| Portweiterleitung IPv4 | **nur TCP 55050 → `192.168.129.208:55050`** (DeNode) | 17.08.2026; DeNode meldet am 06.12.2026 „reachable“ |
| DNS für DHCP-Clients | `192.168.129.210` (AdGuard) | 17.08.2026 |
| IPv6 | aktiv – Geräte bekommen ein öffentliches Präfix per SLAAC | live 06.12.2026 |
| UPnP | unbekannt | offen |

> **Hinweis IPv6:** Der Router verteilt sich selbst per IPv6 als DNS-Server. Clients mit IPv6 können AdGuard dadurch umgehen. Siehe [Offene Punkte](offene-punkte.md).

## Namensauflösung (AdGuard Home)

```mermaid
flowchart LR
    C["Client im LAN"] -->|"DNS :53"| AG["AdGuard Home .210"]
    AG -->|"Rewrite *.tsapanos.com"| C
    AG -->|"DoH"| Q9["Quad9 dns10.quad9.net"]
    C -->|"HTTPS"| NX["nginx .211"]
    NX --> PVE["Proxmox :8006"]
    NX --> QNAP["QNAP :443"]
    NX --> AGUI["AdGuard-WebUI :80"]
```

Lokale Rewrites (live 06.12.2026):

| Name | Antwort | Weg |
|---|---|---|
| `pve.tsapanos.com` | `192.168.129.200` | direkt (Port 8006) |
| `proxmox.tsapanos.com` | `192.168.129.211` | über nginx |
| `qnap.tsapanos.com` | `192.168.129.211` | über nginx |
| `adguard.tsapanos.com` | `192.168.129.211` | über nginx |
| `nginx.tsapanos.com` | `192.168.129.211` | direkt |
| `denode.tsapanos.com` | `192.168.129.208` | direkt (SSH) |

Details: [AdGuard Home](dienste/adguard.md).

## HTTPS

- Domain `tsapanos.com`, DNS bei **Cloudflare**.
- **Let's Encrypt per DNS-01** (Certbot-Plugin `dns-cloudflare`) – dafür muss kein Port 80/443 ins Internet offen sein.
- Ein **Wildcard-Zertifikat** `tsapanos.com` + `*.tsapanos.com` (ECDSA) für alle VHosts; Erneuerung automatisch über `certbot.timer`.
- Details: [nginx](dienste/nginx.md).

## Fernzugriff (Tailscale)

- CT 104 ist **Subnet Router** für `192.168.128.0/23`. Von jedem Tailscale-Gerät sind damit alle LAN-Adressen erreichbar, auch Geräte ohne eigenes Tailscale.
- Tailscale läuft zusätzlich direkt auf dem Proxmox-Host.
- Keine Portweiterleitung für Tailscale nötig (UDP 41641 ausgehend / NAT-Traversal).
- Details: [Tailscale](dienste/tailscale.md).

## Ports (live 06.12.2026)

| System | Port | Dienst | Erreichbar aus |
|---|---|---|---|
| Proxmox | 22/tcp | SSH | LAN, Tailnet |
| Proxmox | 8006/tcp | WebUI/API | LAN, Tailnet |
| Proxmox | 3128/tcp | SPICE-Proxy | LAN |
| DeNode | 22/tcp | SSH | nur `192.168.128.0/23` (UFW) |
| DeNode | 55050/tcp | DeNode | **Internet** (Router-Weiterleitung) |
| AdGuard | 53/udp+tcp, 80/tcp, 22/tcp | DNS, WebUI, SSH | nur `192.168.128.0/23` (UFW) |
| nginx | 80/tcp, 443/tcp | HTTP→HTTPS, HTTPS | UFW: überall; keine Router-Weiterleitung |
| nginx | 22/tcp | SSH | nur `192.168.128.0/23` (UFW) |
| Tailscale-Router | 41641/udp | WireGuard | ausgehend |
| QNAP | 2049/tcp | NFSv4.1 | Export `/QNAP` nur für `.208` |

## Schnelltest aus dem LAN

```bash
ping -c1 192.168.128.1
nslookup proxmox.tsapanos.com 192.168.129.210   # erwartet: 192.168.129.211
curl -sI https://proxmox.tsapanos.com | head -1   # erwartet: HTTP/... 200
```
