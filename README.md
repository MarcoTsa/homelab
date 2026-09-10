# Homelab

Ein selbst betriebenes Homelab mit **Proxmox**, getrennten VMs/LXC, **TrueNAS**, **AdGuard Home**, **Nginx** und **Tailscale**. Diese Dokumentation erklärt den laufenden Aufbau, hält Erfahrungen fest und dient als Grundlage für Wartung und Wiederaufbau.

**Dokumentationsstand: 10. September 2026.** Maßgeblich ist jeweils die letzte bestätigte Änderung aus den verfügbaren Unterhaltungen. Die Systeme wurden für diese Dokumentation nicht verändert oder neu geprüft. Softwareversionen sind historische Belege, keine Aussage über die derzeit neueste Veröffentlichung.

> **Reichweite:** Architektur, Adressplan und wesentliche Betriebsentscheidungen sind dokumentiert. Ein vollständiger, identischer Wiederaufbau ist noch nicht möglich: Ressourcen, Speicherzuordnungen, einzelne Konfigurationen und vorhandene Sicherungen sind nicht vollständig überliefert. Siehe [Quellen und Grenzen](docs/quellen-und-grenzen.md) und [offene Angaben](docs/offene-punkte.md).

## Schnell finden

| Frage | Anlaufstelle |
|---|---|
| Welche IP, welchen Hostnamen oder welche Aufgabe hat ein System? | [Inventar und IP-Plan](docs/inventar.md) |
| Wie hängen die Komponenten zusammen? | [Architektur](docs/architektur.md) |
| Welche Ports sind erreichbar, wie funktionieren DNS und VPN? | [Netzwerk](docs/netzwerk.md) |
| Wie melden sich Administratoren und SMB-Benutzer an? | [Zugänge und Standardkonfiguration](docs/zugang-und-standard.md) |
| Wo liegen Daten und welche Rechte gelten? | [Speicher](docs/speicher.md) |
| Wie warte oder aktualisiere ich einen Dienst? | [Betrieb und Wartung](docs/betrieb.md) sowie die Dienstseiten unten |
| Ein Dienst funktioniert nicht – wo anfangen? | [Fehlerbehebung](docs/fehlerbehebung.md) |
| Host oder Datenträger ausgefallen? | [Notfall und Wiederaufbau](docs/wiederaufbau.md) |
| Welche Sicherungen sind belegt? | [Backupstatus und Sicherungsbedarf](docs/backups.md) |
| Was ist noch geplant oder fehlt? | [Offene Punkte](docs/offene-punkte.md) |
| Was wurde geändert oder entfernt? | [Historie](docs/historie.md) |

## Architektur auf einen Blick

```mermaid
flowchart TD
    Router["Proximus Internet Box"] --> LAN["LAN 192.168.128.0/23"]
    LAN --> PVE["Proxmox Mini-PC"]
    LAN --> QNAP["QNAP NAS"]
    LAN --> Brother["Brother Scanner"]
    PVE --> TN["TrueNAS VM"]
    PVE --> DN["denode VM"]
    PVE --> AG["AdGuard LXC"]
    PVE --> NX["Nginx LXC"]
    TS["Tailscale Subnet Router"] --> LAN
    QNAP -->|"NFS"| DN
    Brother -->|"SMB-Scans"| TN
```

Der Tailscale-Router ist logisch eingezeichnet; seine genaue VM-/LXC-Zuordnung ist nicht belegt. Die Pfeile vom Proxmox-Host kennzeichnen Hosting, keine Netzwerkverkabelung.

## Diensthandbuch

| System | Dokumentation |
|---|---|
| Proxmox und Gastverwaltung | [Proxmox](docs/dienste/proxmox.md) |
| TrueNAS, SMB, Administrator und Benachrichtigungen | [TrueNAS](docs/dienste/truenas.md) |
| AdGuard, Nginx und Tailscale | [Netzwerkdienste](docs/dienste/netzwerkdienste.md) |
| DeNet-Node auf `denode` | [denode](docs/dienste/denode.md) |
| Brother MFC-L5750DW und Scanabläufe | [Brother](docs/dienste/brother.md) |

## Grundsätze

- **Ein unabhängiger Dienst pro VM oder LXC.** Gemeinsam genutzte Hardware und Infrastruktur bleiben trotzdem gemeinsame Ausfallpunkte.
- **Wenig öffentliche Angriffsfläche.** Als einzige öffentliche IPv4-Portweiterleitung ist TCP 55050 zum DeNet-Node bestätigt.
- **Getrennte Rollen.** Administrative Zugänge und persönliche SMB-Nutzung sind getrennt.
- **Keine Geheimnisse im Repository.** Private Adressen und technische Namen sind absichtlich enthalten. Passwörter, private Schlüssel, Tokens, Wiederherstellungscodes und WAN-Adressen gehören nicht hierher.
- **Beleg vor Vermutung.** Bestätigter Betrieb, Zielstandard, vorgeschlagene Wiederherstellung und entfernte Projekte werden ausdrücklich getrennt.

## Lesen und pflegen

Die Tabellen im [Inventar](docs/inventar.md) sind die maßgebliche Stelle für Adressen. Änderungen an Diensten werden zusätzlich auf ihrer Dienstseite und in der [Historie](docs/historie.md) festgehalten. Neue Anleitungen sind keine nachträglichen Belege für bereits umgesetzte Einstellungen.

Für Leser anderer Homelabs: Die privaten Adressen sind Beispiele aus dieser konkreten Installation. Übernehmt sie nur nach Anpassung an euer eigenes Netz. Installationsversionen und nicht dokumentierte Pfade nicht blind übernehmen.
