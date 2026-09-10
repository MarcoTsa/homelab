# Quellen, Status und Grenzen

[Zur Übersicht](../README.md)

## Was ausgewertet wurde

Diese Fassung entstand am 10.09.2026 aus den im Projekt verfügbaren Erinnerungen und Gesprächsauszügen. Das GitHub-Repository `MarcoTsa/homelab` war bei der ersten Prüfung leer; es gab keine vorhandene Dokumentation zu übernehmen. Im Arbeitsverzeichnis lagen keine zusätzlichen Homelab-Dokumente vor.

Eine Suche nach früheren Gesprächen wurde durchgeführt. Der erste Suchlauf lieferte lediglich eine isolierte Zustimmung vom 07.09.2026 ohne zugehörige Konfiguration. Eine gezielte Folgesuche zu TrueNAS lieferte keine weiteren Inhalte wegen eines erschöpften Suchbudgets. Daraus wurden keine technischen Details abgeleitet. Vollständige alte Chats, ursprüngliche Screenshots und frühere exakte Befehlsausgaben standen somit nicht zur Verfügung.

Die Dokumentation erfasst die verfügbaren Informationen umfassend, behauptet aber keine vollständige Einsicht in alle früheren Unterhaltungen. Bestätigte Einstellungen werden nicht erneut zur Prüfung angefordert. Fehlende Werte bleiben offen.

## Belegregister

Die Kennungen dienen als kompakte interne Quellenangabe. Private Chatlinks, Rohprotokolle und Screenshots werden nicht veröffentlicht.

| Kennung | Verfügbarer Beleg | Aussagekraft |
|---|---|---|
| H01 | Erinnerungsstand zu Proxmox, QNAP, Nginx, AdGuard, Domain und Linux-Zugängen | Architektur und ausgewählte Einstellungen; genaue Einrichtungsschritte fehlen |
| H02 | Router-Audit, abgeschlossen 17.08.2026 | Netz, DHCP, Firewall und externer IPv4-Test bestätigt |
| H03 | DeNet-Updateanfragen 07.08. und 14.08.2026 sowie Erinnerungsstand | Versionswünsche und Betriebsform; kein vollständiger Nachweis der zuletzt installierten Version |
| H04 | Homelab-Projekte 04.09.2026 und ausdrückliche Isolationsvorgabe | Eigener Dienst je VM/LXC; Immich gewünscht, Mailprojekt pausiert |
| H05 | SMTP-/SSH-Fehlersuche 04.–05.09.2026 | IP-Konflikt, Tailscale-Testeinfluss, Umzug des damaligen Relay auf .209 |
| H06 | Brother-Funktionsupdate und Relay-Rückbau 05.–06.09.2026 | Direktes Scan-to-Mail funktioniert; Relay, DNS-Einträge und Anbieteraccount entfernt |
| H07 | „TrueNAS einrichten“, 07.09.2026 | Neue Einrichtung nach Löschung alter Daten; Telegram erfolgreich; Pool-/Scrub-/SMART-Arbeiten pauschal bestätigt |
| H08 | „TrueNAS Scan Share einrichten“, 07.09.2026 | Scanablauf funktioniert; Dateinamenentscheidung bestätigt; exakte Freigabewerte fehlen |
| H09 | „TrueNAS VM härten“, 08.09.2026 und zugehöriger Erinnerungsstand | .209, Rollen und Key-Login; neues Dataset/Home-Zuordnung funktioniert; Abschluss der Härtung bestätigt |
| H10 | Auftrag vom 10.09.2026 | Letzter bestätigter Chatstand gilt als Ist-Zustand; außerhalb der Chats keine Änderungen |

## Statusbegriffe

| Status | Bedeutung |
|---|---|
| **Bestätigt** | Durch verfügbare Bestätigung oder festgehaltenen Projektstand belegt |
| **Teilweise belegt** | Funktion oder Abschluss bekannt, konkrete Werte nicht überliefert |
| **Zielstandard** | Gewünschte Konfiguration; nicht automatisch überall umgesetzt |
| **Vorgeschlagener Ablauf** | Neu erstellte Wartungs-/Wiederaufbauanleitung, nicht historisch getestet |
| **Geplant** | Besprochen, aber kein bestätigter Betrieb |
| **Entfernt** | Rückbau bestätigt; gehört nicht ins aktive Inventar |
| **Nicht dokumentiert** | Keine belastbare Angabe verfügbar; bedeutet nicht automatisch „nicht eingerichtet“ |

Spätere Bestätigungen ersetzen frühere Werte. Eine globale Aussage wie „alles geprüft, fertig“ belegt den Abschluss des damaligen Arbeitsumfangs, ersetzt aber keine fehlende Liste einzelner Schalter. Deshalb wird bei TrueNAS nicht erfunden, ob ein alter Account gelöscht oder nur gesperrt wurde.

## Technische Referenzen

Herstellerdokumentation wurde am 10.09.2026 zur Plausibilisierung allgemeiner Abläufe herangezogen. Sie ist **kein Beleg für die lokale Ist-Konfiguration**. Oberflächen und Befehlsoptionen sind mit der tatsächlich installierten Version abzugleichen.

| Thema | Offizielle Quelle |
|---|---|
| Proxmox Backup/Restore | [Proxmox-Quellen: vzdump](https://github.com/proxmox/pve-docs/blob/master/vzdump.adoc), [qmrestore](https://github.com/proxmox/pve-docs/blob/master/qmrestore.adoc) |
| TrueNAS Konfiguration und Secret Seed | [Managing the System Configuration](https://www.truenas.com/docs/scale/systemsettings/advanced/managesysconfig/) |
| TrueNAS Poolimport | [TrueNAS-Dokumentation](https://www.truenas.com/docs/scale/) – passende Version und Abschnitt „Import Pool“ wählen |
| SSH-Serveroptionen | [OpenSSH sshd_config](https://man.openbsd.org/sshd_config) |
| Nginx-Konfigurationswechsel | [Controlling nginx](https://nginx.org/en/docs/control.html) |
| AdGuard-Dateien und Sicherung | [AdGuard FAQ](https://adguard-dns.io/kb/adguard-home/faq/), [Konfiguration](https://github.com/AdguardTeam/AdGuardHome/wiki/Configuration) |
| Tailscale Subnet Router | [Einrichtung](https://tailscale.com/docs/features/subnet-routers/how-to/setup) |
| DeNet-Projekt | [DeNetPRO/Node](https://github.com/DeNetPRO/Node) – nicht als Nachweis des früher verwendeten Installers verstehen |

Bei fehlenden lokalen Installationsdetails gibt es bewusst keinen erfundenen Download-, Installations- oder Update-Einzeiler.
