# Netzwerk, DNS und Erreichbarkeit

[Zur Übersicht](../README.md) · [IP-Plan](inventar.md) · [Netzwerkdienste](dienste/netzwerkdienste.md)

## Router und DHCP

Letzter bestätigter Audit: **17.08.2026**, H02.

| Einstellung | Bestätigter Zustand |
|---|---|
| Router | Proximus Internet Box, DSL |
| Firewall | Medium |
| DMZ | Aus |
| Bridged LAN Host | Aus |
| SIP/PPTP-Einstellungen | Unverändert; konkrete Werte fehlen |
| Secondary Subnet | Deaktiviert |
| DHCP und Gateway | Siehe [maßgebliche Werte](inventar.md) |
| DNSv4 | AdGuard Home im Router hinterlegt; Funktion bestätigt |
| Öffentliche IPv4-Weiterleitungen | Ausschließlich TCP 55050 → denode:55050 |

Der Mobilfunktest bestätigte damals Port 55050 als offen und 22/80/443/8006/3389 als geschlossen. Das ist ein datierter IPv4-Test, keine vollständige Aussage über IPv6, UPnP oder alle denkbaren Ports. IPv6-Konfiguration und UPnP-Status sind nicht dokumentiert.

## Portübersicht

„Standardport“ beschreibt die Protokollkonvention, keine nachträglich belegte lokale Listener-Konfiguration. Es werden daraus keine neuen Firewallfreigaben abgeleitet.

| Zweck | Protokoll / Port | Erreichbarkeit und Beleg |
|---|---|---|
| DeNet | TCP 55050 | Routerweiterleitung auf `192.168.129.208:55050`, extern erfolgreich getestet |
| Nginx SSH | TCP 22 | Lokaler UFW-Regelsatz 22/80/443 bestätigt |
| Nginx HTTP/HTTPS | TCP 80/443 | UFW-Freigaben und HTTPS-Funktion bestätigt; keine WAN-Weiterleitung |
| SSH anderer Systeme | TCP 22 als Standard | TrueNAS-Key-Zugang bestätigt; individuelle Firewallregeln nicht vollständig bekannt |
| Proxmox WebUI | TCP 8006 als Standard | Üblicher Direktzugang; exakte Proxykonfiguration unbekannt |
| DNS | UDP/TCP 53 als Standard | AdGuard als funktionierender DNSv4-Server belegt; individuelle ACLs unbekannt |
| SMB | TCP 445 als Standard | TrueNAS-Netzwerkordner/Scan funktioniert; keine öffentliche Freigabe dokumentiert |
| NFS | TCP/UDP 2049 als Standard | QNAP → denode bestätigt; Version und Zusatzports nicht dokumentiert |
| Brother Mail | Nicht dokumentiert | Funktioniert direkt; Anbieter, Port, TLS-Modus nicht zuverlässig überliefert |
| Tailscale | Keine dedizierte WAN-Weiterleitung dokumentiert | Remote-Zugriff über Subnet Router; nicht mit einem Exit Node gleichsetzen |

NFSv3 kann weitere RPC-Ports benötigen. Ohne Protokollversion ist eine pauschale „nur 2049“-Firewallregel keine belastbare Wiederherstellungsvorgabe.

## DNS, Reverse Proxy und HTTPS

```mermaid
flowchart TD
    Client["LAN-Client"] --> Resolver["DNS-Weg über Router oder AdGuard"]
    Resolver --> AdGuard["AdGuard Home"]
    AdGuard --> Upstream["Upstream nicht dokumentiert"]
    Client -->|"HTTPS bei passendem DNS und VHost"| Nginx["Nginx"]
    Nginx --> Backend["Konfiguriertes Backend"]
    Cloudflare["Cloudflare: tsapanos.com"] -.->|"Records nicht vollständig überliefert"| Resolver
```

Bestätigt sind die Domainverwaltung bei Cloudflare, besprochene Service-Subdomains, Nginx ohne Manager und funktionierendes HTTPS. Nicht bestätigt sind eine vollständige VHost-Liste, DNS-Rewrites in AdGuard, Upstream-DNS-Anbieter, Zertifikatsdateien, ACME-Challenge-Verfahren oder eine automatische Zertifikatserneuerung.

Keine A-Records mit einer WAN-IP aus dieser Dokumentation erzeugen. Für den Wiederaufbau ist eine privat gesicherte DNS-/Proxy-Konfiguration oder eine bewusste neue Konfiguration nötig.

## Tailscale

Der Subnet Router hat eine feste LAN-Adresse und erschließt das komplette /23. Tailscale-IPs, Gerätenamen, Grants/ACLs, Auth-Keys und konkrete Betriebssystemparameter sind nicht dokumentiert. Auth-Keys und andere Zugangsdaten gehören auch künftig nicht ins Repository.

Bei den lokalen Windows-SSH-Tests am 05.09. wurde Tailscale zeitweise deaktiviert, weil es die Tests beeinflusste. Daraus folgt weder eine dauerhaft deaktivierte Nutzung noch eine allgemeine Empfehlung, das VPN abzuschalten.

## Vorgeschlagene Funktionsprüfung nach Wiederherstellung

Auf einem Windows-PC im Heimnetz:

```powershell
ipconfig /all
Test-NetConnection 192.168.128.1
nslookup pve.tsapanos.com 192.168.129.210
Test-NetConnection 192.168.129.211 -Port 443
Test-NetConnection 192.168.129.209 -Port 22
Test-NetConnection 192.168.129.209 -Port 445
```

1. Adresse und Maske müssen zum /23 passen; Gateway gemäß Inventar.
2. Eine DNS-Antwort muss zum beabsichtigten Zugriffsweg passen. Da die Recordwerte fehlen, ist nicht jede Antwort automatisch richtig.
3. TCP-Tests belegen nur den Verbindungsaufbau; danach tatsächlich WebUI, SSH oder SMB anmelden.
4. Remote-Tailscale separat aus einem fremden Netz prüfen; lokale Tests und Remote-Tests nicht vermischen.
5. Einen WAN-Test nur aus einem externen Netz durchführen. Den privaten Hostnamen oder die WAN-Adresse dafür privat verwenden und das Testergebnis ohne WAN-Adresse dokumentieren.

Bei Fehlern: [systematische Fehlersuche](fehlerbehebung.md).
