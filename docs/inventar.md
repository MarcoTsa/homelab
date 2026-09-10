# Inventar und IP-Plan

[Zur Übersicht](../README.md) · [Netzwerk](netzwerk.md) · [Quellen](quellen-und-grenzen.md)

## Netzwerkparameter – maßgeblicher Stand

| Parameter | Wert | Beleg |
|---|---|---|
| LAN | `192.168.128.0/23` | H02 |
| Subnetzmaske | `255.255.254.0` | Aus /23 abgeleitet |
| Nutzbarer Adressbereich | `192.168.128.1` bis `192.168.129.254` | Aus /23 abgeleitet |
| Broadcast | `192.168.129.255` | Aus /23 abgeleitet |
| Gateway | `192.168.128.1` | H02 |
| DHCP-Pool | `192.168.129.0` bis `192.168.129.180` | H02 |
| DNSv4 im Router | `192.168.129.210` | H02 |
| Tailscale-Subnetzroute | `192.168.128.0/23` | H01/H05 |
| Früheres Secondary Subnet | `192.168.1.0/24`, deaktiviert | H02 |

`192.168.129.0` ist innerhalb dieses /23 eine nutzbare Hostadresse. Das Netz darf beim Wiederaufbau nicht versehentlich als /24 konfiguriert werden.

## Aktive Systeme und bekannte Adressen

| System | Private IPv4 | Hostname / Domain | Plattform, ID | Aufgabe / letzter Beleg |
|---|---|---|---|---|
| Proximus Internet Box | `192.168.128.1` | Nicht dokumentiert | Physischer DSL-Router | Gateway, DHCP, Firewall; 17.08.2026 |
| Brother MFC-L5750DW | `192.168.129.100` | Nicht dokumentiert | Physischer Monolaser-MFP | Druck, Scan-to-Mail und Netzwerkordner; 07.09.2026 |
| QNAP TS-431P | `192.168.129.124` | Nicht dokumentiert | Physisches NAS | NFS-Speicher für denode; H01/H02 |
| Proxmox | `192.168.129.200` | `pve.tsapanos.com` | Mini-PC, kein Gast | Virtualisierung; H01 |
| denode | `192.168.129.208` | `denode`, `denode.tsapanos.com` | Ubuntu-VM; VM-ID nicht dokumentiert | DeNet-Node; zuletzt Zugangstests 05.09.2026 |
| TrueNAS | `192.168.129.209` | `truenas.tsapanos.com` als besprochene Domain; interne Hostname-Einstellung unbekannt | VM; VM-ID nicht dokumentiert | NAS und SMB, gehärtet; 08.09.2026 |
| AdGuard Home | `192.168.129.210` | Nicht dokumentiert | Eigener LXC; CT-ID unbekannt | DNS-Filter; H01/H02 |
| Nginx | `192.168.129.211` | `nginx.tsapanos.com` als besprochene Domain | Eigener LXC; CT-ID unbekannt | Reverse Proxy, HTTPS; H01 |
| Tailscale Subnet Router | `192.168.129.212` | Nicht dokumentiert | Gasttyp, Host und ID nicht dokumentiert | Remote-Zugang zum LAN; statische IP bestätigt 05.09.2026 |

**Adressvergabe:** Infrastruktur oberhalb `.180` liegt außerhalb des DHCP-Pools. QNAP ist als feste/reservierte Adresse dokumentiert. Brother hat eine am Gerät gesetzte statische Adresse innerhalb des Pools; eine zusätzliche DHCP-Ausnahme oder Reservierung ist nicht überliefert. Das ist eine offene Dokumentationslücke, kein nachgewiesener aktueller Konflikt.

Eine besprochene Domain belegt weder einen derzeit korrekten DNS-Record noch einen funktionierenden Proxy-VHost. Insbesondere die Anpassung von `truenas.tsapanos.com` an die neue IP ist nicht im Detail belegt.

## Hardware und Ressourcen

| Komponente | Bekannt | Nicht dokumentiert |
|---|---|---|
| Proxmox Mini-PC | Host; NVMe für Proxmox; HDDs an TrueNAS durchgereicht | Modell, CPU, RAM, NVMe-Kapazität, Gastdisk-Ablage, NICs, Bridge-Name, Proxmox-Version |
| TrueNAS-Datenträger | HDD-Passthrough an VM | Anzahl, Kapazitäten, stabile Gerätekennungen, Controller-/Disk-Passthrough-Verfahren, Pooltopologie |
| QNAP TS-431P | Vier HDDs | Größen, RAID-Level, Pool/Volume, Firmware, Exportpfad |
| Gäste | Aufgaben und Form VM/LXC wie oben | CPU, RAM, Bootdisk, Autostart-Reihenfolge; bei LXC Privilegierungsmodus |
| denode OS | Ubuntu Server 25.04 laut letztem überliefertem Stand | Patchlevel und etwaige später bestätigte Versionsausgabe |
| TrueNAS OS | TrueNAS; genaue Edition/Release nicht überliefert | Exakte Version, Bootdisk-Größe |
| Nginx/AdGuard OS | Linux-LXC | Distribution und Version |

Es werden keine Standardwerte wie „2 CPU / 4 GB RAM“ als historische Ressourcen eingetragen.

## Nicht aktive oder überholte Zuordnungen

| Früherer Eintrag | Einordnung |
|---|---|
| TrueNAS `.206` | Veraltet; seit 08.09.2026 gilt `.209` |
| SMTP-Relay CT `105`, `.209` | Vollständig entfernt; die IP wurde später TrueNAS zugeordnet |
| SMTP-Relay `.212` | Fehlversuch mit Konflikt zum Tailscale-Router; niemals als aktuelle Zuordnung übernehmen |
| `dnode` / `deno` | Keine maßgeblichen Hostnamen; korrekt ist `denode` |

Die ehemalige CT-ID `105` ist kein Beleg für die ID der TrueNAS-VM. Ob `.206` oder CT-ID `105` heute frei sind, lässt sich aus dem bloßen Rückbau nicht als dauerhafte Reservierung ableiten.
