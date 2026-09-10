# Proxmox

[Zur Übersicht](../../README.md) · [Inventar](../inventar.md) · [Wiederaufbau](../wiederaufbau.md)

## Zweck und Ist-Stand

Proxmox ist der Virtualisierungshost auf einem Mini-PC. Er betreibt die TrueNAS- und denode-VM sowie die separaten AdGuard- und Nginx-LXC. NVMe für Proxmox und HDD-Passthrough an TrueNAS sind überliefert (H01). Host-IP und FQDN stehen im [Inventar](../inventar.md).

Nicht dokumentiert sind Hostversion, CPU/RAM, Netzwerkbridge, Storage-IDs, Gastressourcen, Autostartkonfiguration und ein eingerichteter Backupjob. CT-ID `105` ist ausschließlich für den gelöschten SMTP-Relay belegt.

## Zugriff

Der übliche direkte Proxmox-Webzugang ist `https://192.168.129.200:8006`. Dieser Standardzugang ist für die Wiederherstellung nützlich; die genaue vorhandene URL-/Proxykonfiguration ist nicht überliefert. Bei einer Zertifikatswarnung Identität und Zertifikat prüfen, statt Warnungen pauschal zu ignorieren.

`pve.tsapanos.com` ist der bekannte FQDN. Ein eigener SSH-Key und die weitere SSH-Härtung wurden geplant; aus den verfügbaren Auszügen lässt sich ihr Abschluss auf dem Host nicht separat belegen. Einen Proxmox-WebUI-Realm wie `@pam` nicht ohne Kenntnis des tatsächlichen Kontos voraussetzen.

## Wartung – vorgeschlagener Ablauf

1. Wartungsfenster festlegen: Alle lokalen Gäste können vom Hostneustart betroffen sein.
2. Vorher sicherstellen, dass ein brauchbares Gastbackup und die separate Sicherung wichtiger Nutzdaten existieren; aktueller Bestand siehe [Backupstatus](../backups.md).
3. Gast- und Hostversion, Speicherbelegung sowie Release-Hinweise prüfen.
4. Paketupdates über den zur installierten Proxmox-Version passenden Updateweg durchführen. Keine geratenen Repository-URLs oder Subscription-Einstellungen eintragen.
5. Vor nötigem Neustart speicherabhängige Anwendungen kontrolliert beenden; TrueNAS erst nach seinen Clients herunterfahren.
6. Nach Hoststart zuerst Netzwerk-/Speichergrundlagen, dann abhängige Dienste starten. Eine vorhandene automatische Reihenfolge ist nicht belegt.
7. WebUI, Gastzustände, TrueNAS-Pool, DNS, NFS-Mount und Node-Funktion prüfen.

### Übliche lesende Proxmox-Befehle

Nur auf dem Proxmox-Host und mit passender Berechtigung:

```bash
pveversion -v
qm list
pct list
pvesm status
```

Für eine **tatsächlich bekannte** ID:

```bash
qm config <VM_ID>
pct config <CT_ID>
```

Die spitzen Platzhalter sind nicht ausführbar; vor Nutzung ersetzen. Ausgaben können interne oder sensible Werte enthalten und werden nicht ungeprüft in Git übernommen.

## Konfigurationsorte

Dies sind Standardorte von Proxmox/Linux, keine Kopie der vorhandenen Dateien:

| Ort | Bedeutung |
|---|---|
| `/etc/pve/qemu-server/<VM_ID>.conf` | VM-Konfiguration, unter anderem Diskzuordnung |
| `/etc/pve/lxc/<CT_ID>.conf` | LXC-Konfiguration |
| `/etc/pve/storage.cfg` | Proxmox-Storage-Definitionen |
| `/etc/network/interfaces` | Häufiger Ort der Host-Netzwerkkonfiguration |

Konfigurationen privat sichern und als Referenz verwenden. Beim Neuaufbau nicht das gesamte `/etc/pve` blind überschreiben. HDD-Passthrough erst nach Abgleich der richtigen Datenträger wiederherstellen.

## Wiederherstellung und Erfolgskriterien

Siehe [zentralen Notfallplan](../wiederaufbau.md). Erfolgreich ist die Basis, wenn die WebUI direkt per IP erreichbar ist, vorgesehene Storages verfügbar sind, Gäste ohne Adresskonflikt starten und die richtigen HDDs ausschließlich der vorgesehenen TrueNAS-Instanz zur Verfügung stehen.
