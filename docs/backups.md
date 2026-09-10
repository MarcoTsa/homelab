# Backupstatus und Sicherungsbedarf

[Zur Übersicht](../README.md) · [Notfall und Wiederaufbau](wiederaufbau.md)

## Ehrlicher Ist-Stand

**Ein vollständiges, regelmäßig laufendes Backup und ein erfolgreicher Gesamtrestore sind in den verfügbaren Quellen nicht belegt.** Das bedeutet nicht, dass keine Sicherungen existieren. Ziel, Rhythmus, Aufbewahrung, Verschlüsselung und letzter Restoretest sind nicht dokumentiert.

| Bereich | Bestätigt | Nicht belegt |
|---|---|---|
| SSH-Schlüssel | Verwaltung in Bitwarden | Unabhängiger Notfallzugriff auf Tresor und Wiederherstellung |
| TrueNAS | Pool, Scrub-/SMART-Arbeiten, Telegram | Config-Export, Snapshotplan, Replikation, unabhängiges Datenbackup |
| Proxmox/Gäste | Betrieb und Gasttrennung | vzdump-/PBS-Jobs, Sicherungsziel, Zeitplan, Aufbewahrung, Restoretest |
| QNAP/NFS | Produktiver Speicher für Node | Separate Datensicherung und QNAP-Konfigurationsexport |
| Netzwerkdienste | Laufende Konfigurationen teilweise bekannt | Private Exporte von DNS, Nginx, AdGuard, Router und Tailnetregeln |
| Brother | Funktionierende Profile | Gesicherte Profil-/Gerätekonfiguration |

Ein Pool, RAID, SMART-Test oder Scrub ist kein unabhängiges Backup. Auch ein Snapshot im selben Pool schützt nicht vor dem Verlust dieses Pools. Eine öffentliche Dokumentation enthält keine Nutzdaten oder Geheimnisse zur vollständigen Wiederherstellung.

## Vorgeschlagener privater Sicherungsumfang

Diese Liste ist **Sicherungsbedarf**, kein behaupteter vorhandener Bestand.

| Bestandteil | Wofür nötig | Besonderheit |
|---|---|---|
| Proxmox-Hostnetz und Storage-/Gastkonfiguration | Host, Bridges, Ressourcen und Zuordnungen rekonstruieren | Als Referenz sichern, nicht blind auf neue Hardware kopieren |
| VM-/LXC-Backups | Gast-Bootsystem und enthaltene Gastdaten wiederherstellen | Einbezogene Disks/Mounts tatsächlich kennen |
| HDD-Zuordnung | Richtige TrueNAS-Datenträger durchreichen | Stabile Gerätekennungen privat festhalten |
| TrueNAS-Konfiguration inklusive Secret Seed | Dienste, Accounts und verschlüsselte Konfigurationsfelder | Streng vertraulich; Seed ermöglicht Entschlüsselung von Konfigurationsfeldern |
| Gegebenenfalls Pool-/Dataset-Schlüssel | Verschlüsselte Nutzdaten entsperren | Verschlüsselung ist nicht als aktiv belegt; Config-Seed ist kein Ersatz für Datenkeys |
| Unabhängige TrueNAS-Datenkopie | Verlust der Datenplatten überstehen | ACLs und Eigentümer mit berücksichtigen |
| QNAP-Konfiguration und unabhängige benötigte Datenkopie | NFS-Export und Daten wiederherstellen | Nicht durch denode-VM-Backup abgedeckt annehmen |
| Node-Konfiguration, Identität, Unit und Installationsinformationen | Denselben Node wiederherstellen | Enthält möglicherweise besonders sensible Schlüssel |
| Nginx-Konfiguration und TLS-Material | Proxy und HTTPS wiederherstellen | Private Schlüssel nicht veröffentlichen |
| AdGuard-Konfiguration und Daten | DNS-Regeln, Filter und Einstellungen | Konsistent sichern; Installationspfad fehlt |
| Router-/Cloudflare-/Tailscale-Konfiguration | Netzwerk, Namensauflösung und Remotezugang | WAN-Werte und Zugangsdaten bleiben privat |
| Brother-Profile | Scanabläufe rekonstruieren | Empfänger, Konten und Kennwörter bleiben privat |
| 2FA-/Tresor-Notfallmaterial | Zugang bei Geräte-/Accountverlust | Unabhängig von ausgefallenen Homelab-Diensten erreichbar halten |

## Was Gastbackups nicht automatisch abdecken

- Die an TrueNAS durchgereichten physischen HDDs sind nicht als Bestandteil eines VM-Backups zugesichert. Ihre Nutzdaten brauchen einen eigenen Sicherungsweg.
- Der QNAP-NFS-Datenbestand gehört nicht automatisch zum Backup der Ubuntu-Bootdisk.
- Zusätzliche LXC-Mountpoints oder externe Bind-Mounts sind nicht automatisch gesichert. Die Proxmox-Konfiguration und Backupauswahl sind maßgeblich.
- Ein Snapshot des Node-Gasts und gleichzeitig veränderte externe NFS-Daten ergeben nicht zwangsläufig einen konsistenten Rückkehrpunkt.

## Vorgeschlagener Sicherungsablauf

1. Pro Dienst festlegen, welche Daten unersetzbar sind und welcher Ausfall überstanden werden soll.
2. Konfigurationen und Secrets privat exportieren; aktuelle Datensicherungen getrennt vom betroffenen Speichersystem aufbewahren.
3. Für laufende Anwendungen ein konsistentes Verfahren wählen, gegebenenfalls den Dienst kontrolliert stoppen.
4. Ergebnis, Zeitpunkt, Umfang und Fehlerstatus dokumentieren. Keine „grüne“ Sicherung annehmen, wenn externe Daten gar nicht enthalten waren.
5. Einen Restore in einer isolierten Testumgebung durchführen. Produktive IPs, Node-Identität und Schreibzugriffe auf produktive Disks nicht doppelt aktivieren.
6. Nachweisen, dass Anmeldung, Datenlesen und die eigentliche Nutzerfunktion funktionieren.

Sicherungsfrequenz, Aufbewahrung und Zielmedium sind noch festzulegen. Es wird kein neu erfundener Backupserver als bestehende Infrastruktur dargestellt.
