# Notfall und Wiederaufbau

[Zur Übersicht](../README.md) · [Backupstatus](backups.md) · [Fehlerbehebung](fehlerbehebung.md)

> **Vorgeschlagener Ablauf, nicht historisch als Gesamtrestore getestet.** Die bekannte Architektur ist rekonstruierbar; eine identische Wiederherstellung hängt von bisher nicht belegten privaten Sicherungen und fehlenden Konfigurationswerten ab. Platzhalter müssen durch echte Werte ersetzt werden. Keine Befehle mit unveränderten Winkelklammern ausführen.

## 1. Lage bestimmen und Zugang erhalten

1. Feststellen, ob nur ein Dienst, ein Gast, der Proxmox-Host oder auch der Datenbestand betroffen ist.
2. Lokalen Zugang herstellen. Bei defektem DNS bekannte IPs nutzen; bei defektem Tailscale ist ein lokaler PC beziehungsweise physischer Konsolenzugang nötig.
3. Fehlerbild und betroffene Komponenten notieren. Bei einem einzelnen Dienst zunächst die [Fehlerbehebung](fehlerbehebung.md) verwenden; nicht unnötig alles neu installieren.
4. Vor Änderungen vorhandene erreichbare Konfigurationen privat sichern.
5. Datenträger unterscheiden: Bootmedium, Gastdisks, TrueNAS-HDDs, QNAP. Die exakten Kennungen sind noch nicht dokumentiert.

**Datenverlustgefahr:** Bei unbekannter Plattenzuordnung keine Installation, Formatierung, Poolneuanlage oder Wipe starten. Einen vorhandenen Datenpool nicht durch einen leeren Pool „reparieren“.

## 2. Wiederherstellungsfall wählen

| Ausfall | Vorrangiger Weg | Was fehlt, wenn keine Sicherung vorliegt? |
|---|---|---|
| Einzelner Dienst, OS intakt | Status/Logs/Netz/Mount prüfen, gezielt reparieren | Exakte Konfiguration einzelner Dienste |
| VM-/LXC-Bootdisk defekt | Gastbackup wiederherstellen oder neue Instanz | Ressourcen, Installationsweg und private Konfiguration |
| Proxmox NVMe defekt, HDDs intakt | Host neu installieren, Gäste wiederherstellen, TrueNAS-Pool importieren | Host-/Gastkonfiguration und Backupbestand |
| TrueNAS-Bootsystem defekt, Pool intakt | TrueNAS neu bereitstellen, Config-Restore und vorhandener Pool | Config-Export, Benutzer-/ACL-Werte, gegebenenfalls Datenkeys |
| TrueNAS-Datenplatten verloren | Unabhängige Datenkopie zurückspielen | Ohne Datenbackup keine Datenwiederherstellung aus dieser Doku |
| QNAP ausgefallen | QNAP/Export wiederherstellen, Node erst nach Mount starten | QNAP-Konfiguration, NFS-Daten und Pfad |
| Nur Remotezugang verloren | Lokal arbeiten, Tailscale separat reparieren | Tailnet-Zugang und konkrete Routerkonfiguration |

## 3. Reihenfolge

```mermaid
flowchart TD
    Access["Lokaler Zugang und Sicherungen"] --> Router["Router und LAN"]
    Router --> PVE["Proxmox"]
    Router --> QNAP["QNAP und NFS"]
    PVE --> DNS["AdGuard DNS"]
    PVE --> TN["TrueNAS und SMB"]
    PVE --> Base["denode-Bootsystem"]
    DNS --> Proxy["Nginx und Namen prüfen"]
    QNAP --> Mount["NFS-Mount prüfen"]
    Base --> Mount
    Mount --> Node["Node starten"]
    TN --> Scan["Brother Scan testen"]
    Router --> VPN["Tailscale wiederherstellen"]
```

QNAP kann unabhängig von Proxmox vorbereitet werden. Tailscale kann lokal nach Wiederherstellung seiner tatsächlichen Plattform starten. Die Grafik behauptet keine heute konfigurierte Proxmox-Autostartreihenfolge.

## 4. Router und LAN

1. Routerzugang lokal herstellen; private Provider-/Gerätezugangsdaten bereithalten.
2. LAN, /23-Maske, Gateway und DHCP-Bereich gemäß [Inventar](inventar.md) konfigurieren.
3. Feste Adressen/Reservierungen wiederherstellen. QNAP und Brother liegen innerhalb des DHCP-Pools; doppelte Vergabe ausschließen. Die Brother-DHCP-Absicherung ist nicht überliefert.
4. Firewall Medium, DMZ aus, Bridged LAN Host aus und Secondary Subnet deaktiviert gemäß [Routerstand](netzwerk.md) übernehmen.
5. AdGuard als DNSv4 setzen, sobald er wieder verfügbar ist. Bis dahin Rettung per IP durchführen; kein nicht dokumentiertes öffentliches DNS als historischen Zustand eintragen.
6. Nur die dokumentierte TCP-55050-Weiterleitung zum Node wiederherstellen. Administration nicht durch spontane WAN-Freigaben ermöglichen.
7. IP, Maske und Gateway eines Clients prüfen. Gateway und vorhandene lokale Geräte müssen erreichbar sein.

SIP/PPTP-Einzelwerte, IPv6 und UPnP lassen sich nicht exakt rekonstruieren. Routerexport und fehlende Details stehen in der [Lückenliste](offene-punkte.md).

## 5. Proxmox wieder bereitstellen

1. Geeignetes Proxmox-Installationsmedium und Konsole bereithalten. Die alte genaue Version ist unbekannt; Backupkompatibilität vor der Versionswahl prüfen.
2. **Installationsziel zweifelsfrei bestimmen.** TrueNAS-Datenplatten dürfen nicht formatiert werden. Falls nötig, Datenplatten vor der Installation physisch trennen und ihre Zuordnung festhalten.
3. Proxmox auf dem vorgesehenen Bootmedium installieren und bekannte Host-IP sowie FQDN setzen.
4. Netzwerkbridge und Storages anhand privater Konfiguration rekonstruieren. Bridge-Name und Storage-IDs sind nicht überliefert.
5. WebUI direkt per IP öffnen, Hostzustand und Zielstorage prüfen.
6. Gastbackups einbinden. Zunächst ohne automatische Starts wiederherstellen und Netzwerk-/Diskzuordnungen kontrollieren.

### Restore aus einem tatsächlich vorhandenen Proxmox-Backup

Der GUI-Weg über Storage → Backup → Restore ist für die Sichtprüfung der Zuordnungen geeignet. Alternativ, auf dem Host mit ausreichenden Rechten:

```bash
qmrestore <VM_BACKUP_ARCHIV> <FREIE_VM_ID> --storage <ZIEL_STORAGE_ID>
pct restore <FREIE_CT_ID> <CT_BACKUP_ARCHIV> --storage <ZIEL_STORAGE_ID>
```

Dies sind Proxmox-Standardschemata. Archiv, ID und Storage müssen aus einem vorhandenen Backup beziehungsweise der neuen Umgebung kommen. Vor Nutzung die Hilfe der installierten Version beachten. PBS-Wiederherstellung kann einen anderen Quellbezug als ein lokales Archiv nutzen.

**Überschreibungs-/Konfliktrisiko:** Nur freie IDs verwenden und keine bestehende Instanz überschreiben. Ein Restore-Test muss isoliert bleiben; nicht zwei Gäste mit derselben IP oder Node-Identität gleichzeitig ins produktive LAN bringen. Der gelöschte Relay-CT `105` ist kein Wiederherstellungsziel für TrueNAS.

### Ohne Gastbackup

Neue Instanzen gemäß [Zielstandard](zugang-und-standard.md) erstellen. Ressourcen neu dimensionieren und als neue Entscheidung dokumentieren. Identische historische Werte sind nicht verfügbar. Daten-/Konfigurationswiederherstellung für jeden Dienst bleibt zusätzlich erforderlich.

## 6. TrueNAS und Daten

1. VM-Bootumgebung aus Backup wiederherstellen oder TrueNAS neu installieren; passende Version zur vorhandenen Konfigurationssicherung wählen.
2. HDDs anhand sicherer Gerätezuordnung wieder durchreichen. Datenplatten dürfen nicht gleichzeitig schreibend von einer zweiten TrueNAS-Instanz oder dem Host verwaltet werden.
3. Netzwerk auf die aktuelle Adresse aus dem Inventar setzen. Bei Config-Restore auf alte IP-/Interfacewerte achten; Konsole offenhalten.
4. Falls vorhanden, privaten TrueNAS-Konfigurationsexport nach Herstellerverfahren einspielen. Export mit Secret Seed ermöglicht die Wiederherstellung verschlüsselter Konfigurationsfelder; Nutzdaten sind darin nicht enthalten.
5. Vorhandenen Pool erkennen lassen beziehungsweise **importieren**, wenn er noch nicht eingebunden ist. Gegebenenfalls privat gesicherte Verschlüsselungskeys verwenden.
6. **Bei fehlendem Pool:** Plattenzuordnung und Zustand klären. Nicht einfach „Create Pool“ wählen. Bei zerstörten Datenträgern ist ein bewusst neuer Pool plus unabhängiger Datenrestore nötig.
7. Datasets, Benutzer, Gruppen, Home-Zuordnung, SMB und ACLs prüfen beziehungsweise aus gesicherten Werten wiederherstellen. Gleiche Namen ohne korrekte UID/GID reichen nicht als Rechtewiederherstellung.
8. `admin-tsapanos` mit WebUI-2FA, Key-SSH und sudo herstellen; `truenas_mt` getrennt für SMB. Alte Notfall-/Adminzugänge erst nach erfolgreichem zweiten Login einschränken.
9. Telegram, Scrub und SMART-Aufgaben anhand privater Konfiguration wiederherstellen. Die alten konkreten Termine sind nicht dokumentiert und dürfen bei Neufestlegung nur als neue Werte eingetragen werden.

**Prüfen:** Poolzustand, ausgewählte Dateien lesen, SMB-Rollentest, Testscan, Adminlogin und Telegram-Test. Ein „Online“-Pool allein beweist weder vollständige Daten noch richtige Rechte.

## 7. AdGuard, Nginx und Tailscale

1. AdGuard-LXC wiederherstellen; bekannte IP und Router-DNS nutzen. Private YAML-/Datenkopie zurückspielen, sofern vorhanden.
2. Direkte DNS-Anfrage an AdGuard testen. Danach den normalen Client-DNS-Weg prüfen.
3. Nginx-LXC mit privater VHost-/TLS-Konfiguration wiederherstellen. Alle Backendziele mit dem aktuellen Inventar vergleichen.
4. Nginx-Konfiguration testen, neu laden und die tatsächlich eingerichteten Hostnamen öffnen. Exakte VHosts und Zertifikatsverfahren fehlen ohne Sicherung.
5. Tailscale auf seiner eigenen wiederhergestellten/neuen Plattform betreiben; private Tailnet-Anmeldung, Forwarding, Route und Zugriffsregeln gemäß [Dienstseite](dienste/netzwerkdienste.md) einrichten.
6. Tailscale aus einem fremden Netz prüfen. Bei lokalem Testeinfluss nach [Fehlerbehebung](fehlerbehebung.md) lokale und entfernte Wege trennen.

## 8. QNAP und denode

1. QNAP starten oder aus seiner eigenen Konfiguration wiederherstellen. Richtige IP, gesunden Speicher und vorhandene Daten sicherstellen.
2. Tatsächlichen NFS-Export mit den richtigen Clientrechten bereitstellen. Exportpfad, Version und Optionen sind nicht dokumentiert.
3. denode-Bootsystem und privat gesicherte Mountkonfiguration wiederherstellen.
4. **Vor Node-Start:** per `findmnt` sicherstellen, dass der erwartete Pfad wirklich auf QNAP zeigt. Bei fehlendem Mount stoppen; nicht auf die Bootdisk ausweichen.
5. Tatsächliche Node-Unit, Programmfassung, Konfiguration und Identität wiederherstellen. Kein neues Wallet und keinen beliebigen Ersatzdatenpfad als identischen Restore darstellen.
6. Erst jetzt Node starten und [Status/Logs](dienste/denode.md), Anwendungsfunktion und TCP 55050 prüfen.

Ohne Unit, Installationsquelle, NFS-Pfad und private Node-Konfiguration kann der bisherige Node nicht präzise rekonstruiert werden.

## 9. Brother

1. Geräteadresse erhalten/wiederherstellen und Adresskonflikt ausschließen.
2. TrueNAS-Scanprofil gemäß [Brother-Handbuch](dienste/brother.md) aus den echten Profildaten wiederherstellen.
3. Zwei Scans erstellen und Dateianlage, Lesbarkeit und Namenskollisionen prüfen.
4. Direktes Scan-to-Mail separat testen beziehungsweise mit privat gesicherten Profilwerten wiederherstellen.
5. Den entfernten SMTP-Relay nicht neu aufbauen.

## 10. Abschluss und Wiederherstellbarkeit

| Prüfung | Erwartetes Ergebnis |
|---|---|
| Proxmox direkt erreichbar | Verwaltung ohne DNS-/VPN-Abhängigkeit möglich |
| Inventar | Jede aktive Adresse eindeutig, TrueNAS .209, Tailscale .212 |
| Daten | TrueNAS-/QNAP-Daten tatsächlich lesbar |
| Rechte | Admin und SMB-Rollen getrennt, Scan funktioniert |
| Netzwerkdienste | DNS liefert beabsichtigte Ziele, konfigurierte HTTPS-Dienste funktionieren |
| Node | QNAP-Mount richtig, Anwendung funktionsfähig, Porttest erfolgreich |
| Remote | Tailscale-Zugriff aus fremdem Netz funktioniert |
| Meldungen | Telegram-Test empfangen |
| Dokumentation | Neue Versionen, Ressourcen und abweichende Entscheidungen eingetragen |

**Bereits aus der Dokumentation ableitbar:** logischer Aufbau, Adressplan, Routerkernkonfiguration, Diensttrennung, Rollenprinzip und Diagnosewege.

**Nur mit zusätzlichen Angaben/Sicherungen identisch wiederherstellbar:** Gäste, TrueNAS-Pools/ACLs, NFS-Zuordnung, DNS-/TLS-Konfiguration, Node-Identität, Scanprofile und Zeitpläne.

**Bei vollständigem Datenverlust nicht aus Dokumentation ersetzbar:** Nutzdaten, private Schlüssel und Zugangswiederherstellung. Dafür sind unabhängige private Sicherungen erforderlich; ihr Bestand ist nicht belegt.
