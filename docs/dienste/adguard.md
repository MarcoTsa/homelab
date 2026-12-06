# AdGuard Home

[Übersicht](../../README.md) · [Netzwerk](../netzwerk.md)

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| Plattform | CT 102, Debian 13, 1 vCPU, 512 MiB, 8 GB |
| IP | `192.168.129.210/23` |
| Version | AdGuard Home v0.107.78, installiert unter `/opt/AdGuardHome` |
| WebUI | Port 80 im CT, von außen über `https://adguard.tsapanos.com` (nginx) |
| DHCP | aus (macht der Router) |

## DNS-Einstellungen

| Einstellung | Wert |
|---|---|
| Upstream | Quad9 per DNS-over-HTTPS `https://dns10.quad9.net/dns-query` |
| Bootstrap | `9.9.9.10`, `149.112.112.10` (+ IPv6) |
| DNSSEC | an |
| Cache | 4 MB |
| Rate-Limit | 20 Anfragen/s pro /24 |
| Filterlisten | AdGuard DNS filter, AdAway Default Blocklist |
| Blockierte Dienste | betano, betfair, betway, blaze, douban, mail_ru, ok, onlyfans, vk, zhihu |
| Query-Log | 90 Tage |
| Statistik | 1 Tag |

## Lokale Rewrites

Siehe [Netzwerk](../netzwerk.md#namensauflösung-adguard-home). Rewrites werden in der WebUI unter *Filters → DNS rewrites* gepflegt.

## Firewall

UFW: 22/tcp, 53/udp, 53/tcp, 80/tcp nur aus `192.168.128.0/23`.

## Wartung

- Update über die WebUI (*Settings → General → Check for updates*) oder `/opt/AdGuardHome/AdGuardHome --update`.
- Konfiguration: `/opt/AdGuardHome/AdGuardHome.yaml`. Vor manuellen Änderungen den Dienst stoppen, sonst überschreibt AdGuard die Datei beim Beenden.
- Fällt AdGuard aus, haben LAN-Clients kein DNS (Router verteilt nur AdGuard per IPv4). Notlösung: am Client vorübergehend `1.1.1.1` setzen.
