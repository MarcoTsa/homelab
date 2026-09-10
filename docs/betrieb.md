# Betrieb und Wartung

[Zur Übersicht](../README.md) · [Backups](backups.md) · [Fehlerbehebung](fehlerbehebung.md)

## Was bereits eingerichtet ist

| Maßnahme | Belegter Stand |
|---|---|
| TrueNAS Telegram-Alerts | Erfolgreich eingerichtet und getestet am 07.09. |
| TrueNAS Poolstatus / Scrub / SMART | Arbeiten bestätigt; genaue Intervalle und Ergebnisse fehlen |
| denode unattended-upgrades | Laut Erinnerungsstand aktiviert |
| Nginx UFW und SSH-Key | Bestätigt; Details siehe Zugangsmatrix |
| Zentrales Monitoring / Uptime-Dashboard | Nicht dokumentiert |
| Regelmäßige unabhängige Backups / Restoretests | Nicht dokumentiert |

## Vorgeschlagene Routine, kein eingerichteter Zeitplan

| Anlass | Tätigkeit | Erfolgskriterium |
|---|---|---|
| Nach Änderungen | Betroffenen Dienst und seine Abhängigkeiten testen | Tatsächliche Nutzerfunktion funktioniert |
| Regelmäßig im Wartungsfenster | Kapazität, Dienstfehler, NAS-Zustand, Updatehinweise und Backupresultate ansehen | Keine ungeklärten Fehler oder fehlgeschlagenen Sicherungen |
| Nach TrueNAS-/Alert-Änderung | Telegram-Test und Pool-/SMB-Prüfung | Test kommt an, Datenzugriff funktioniert |
| Vor Gast-/Hostupdate | Wiederherstellbare Sicherung und Konsolenzugang sicherstellen | Privater Sicherungsbestand verfügbar |
| Nach Restore | Rolle, Daten, DNS, Netzwerk und Dienstfunktion prüfen | Kriterien im Wiederaufbauplan erfüllt |

Es werden keine erfundenen wöchentlichen Scrub- oder täglichen Backupjobs als Ist-Zustand eingetragen.

## Updateweg nach System

| System | Vorgehensweise | Besondere Grenze |
|---|---|---|
| Proxmox | [Host-Wartung](dienste/proxmox.md) | Hostneustart betrifft Gäste; Version/Repositories fehlen |
| TrueNAS | [WebUI-Update und Konfigurationssicherung](dienste/truenas.md) | Kein generisches apt-Upgrade |
| denode | [Node-Update-Runbook](dienste/denode.md) | Unit, Pfad und Installationsweg müssen aus privater Konfiguration kommen |
| Nginx | [Konfiguration prüfen und neu laden](dienste/netzwerkdienste.md) | Paketupdate zusätzlich nach tatsächlicher Distribution |
| AdGuard | [Installationsabhängige Wartung](dienste/netzwerkdienste.md) | YAML und Daten sichern; Installationsart unbekannt |
| Tailscale | [Subnet Router](dienste/netzwerkdienste.md) | Update kann Remotezugang unterbrechen; lokale Konsole vorhalten |
| QNAP | Hersteller-Updateweg der installierten Firmware | Vorher NFS-abhängigen Node berücksichtigen; Firmwarestand unbekannt |
| Brother | Herstellerweg passend zu Gerät/Feature | Funktionierendes Profil privat sichern; Version unbekannt |

## Allgemeine Linux-Diagnose

Nur auf passenden Linux-Systemen und mit den dort verfügbaren Werkzeugen. Nicht als Schreibanleitung für TrueNAS verstehen:

```bash
hostnamectl
ip -br address
ip route
df -hT
systemctl --failed
sudo ss -lntup
```

Diese Ausgaben können mehr als Homelab-relevante Informationen enthalten. Nur bereinigte Ergebnisse veröffentlichen.

Bei einer normalen Debian-/Ubuntu-Instanz kann ein Wartungsfenster mit `sudo apt update` und `apt list --upgradable` vorbereitet werden. Das ist eine vorgeschlagene Paketübersicht, keine Zusage über unterstützte Releases oder einen geeigneten Distributionsupgradepfad. Den tatsächlichen Support- und Releaseweg vor einem Versionswechsel prüfen.

## Änderungsdokumentation

1. Tatsächlich ausgeführte Änderung und Datum festhalten.
2. Maßgebliche Dienstseite und gegebenenfalls Inventar anpassen.
3. Funktionstest mit Ergebnis dokumentieren, ohne Secrets oder Rohlogs.
4. Alte Zuordnung in der Historie erklären, wenn sie bei Fehlersuche relevant bleibt.
5. Private Sicherung der geänderten Konfiguration aktualisieren; nicht ins öffentliche Repository legen.
