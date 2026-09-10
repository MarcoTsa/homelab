# TrueNAS

[Zur Übersicht](../../README.md) · [Speicher](../speicher.md) · [Zugänge](../zugang-und-standard.md)

## Zweck und letzter bestätigter Stand

TrueNAS läuft als eigene Proxmox-VM und stellt NAS-/SMB-Funktionen einschließlich der Brother-Scanablage bereit. Die dauerhafte Adresse ist seit dem neuesten Stand **`192.168.129.209`**. `.206` ist veraltet. Die Einrichtung wurde am 07.09.2026 neu aufgebaut; Zugang und Härtung wurden am **08.09.2026 als fertig und geprüft bestätigt** (H07–H09).

Die TrueNAS-Version und Edition sind nicht exakt überliefert. Die Hinweise unten verwenden Funktionsnamen; Menüpfade können sich je nach Release unterscheiden.

## Bestätigte Funktionen

| Bereich | Bestätigtes Ergebnis | Grenze |
|---|---|---|
| Pool/Grundkonfiguration | Einrichtung nach Löschung alter Daten abgeschlossen | Topologie und Namen fehlen |
| SMB/Scan | Funktioniert | Share, Pfad und Scannerkonto fehlen |
| Administration | `admin-tsapanos`, Full Admin | UID/GID und vollständige Rollenliste fehlen |
| WebUI | 2FA für Admin eingerichtet | Seeds/Recovery gehören nicht ins Repo |
| SSH | Ed25519-Key über Bitwarden, sudo funktioniert | Exakte Dienstschalter und effektive Konfiguration fehlen |
| Home | Neues Dataset angelegt und Nutzer zugeordnet; erfolgreich | Datasetname und Pfad fehlen |
| Persönlicher SMB-Nutzer | `truenas_mt`, kein Admin/SSH | Genaue ACLs fehlen |
| Admin und SMB | Admin hat kein SMB | Nicht als Scannerkonto verwenden |
| Alter Admin / Aufräumen | Anschließende Arbeiten und Abschluss bestätigt | Ob gelöscht, gesperrt oder anders eingeschränkt ist nicht überliefert |
| Alerts | Telegram eingerichtet, Erfolg bestätigt | Severity, Empfänger und genaue Filter fehlen |
| Scrub/SMART | Poolstatus, Scrub-Plan und SMART-Arbeiten bestätigt | Testtypen, Termine, Zielplatten und Ergebnisse fehlen |

Es besteht kein Anlass, den Nutzer die bereits bestätigte Einrichtung erneut durchführen zu lassen. Die fehlenden Einzelwerte begrenzen lediglich die dokumentierte Wiederherstellbarkeit.

## Zugriff und Benutzertrennung

WebUI an der aktuellen IP mit dem eingerichteten HTTPS-/HTTP-Schema öffnen; Schema und direkter Port sind nicht vollständig überliefert. Die besprochene Domain `truenas.tsapanos.com` ist kein Beleg, dass DNS und Nginx nach dem IP-Wechsel angepasst wurden.

SSH mit dem privaten Schlüssel aus Bitwarden beziehungsweise dessen lokal eingerichteter Bereitstellung:

```bash
ssh admin-tsapanos@192.168.129.209
```

Keinen Schlüsselpfad erfinden: Die genaue Bitwarden-/SSH-Agent-Einbindung auf Windows ist nicht dokumentiert. Nach einer Neuinstallation den neuen SSH-Hostkey über die Konsole abgleichen, bevor ein gespeicherter Hostkey ersetzt wird.

## Telegram-Benachrichtigungen

Die integrierte Alert-Funktion wurde statt E-Mail gewählt und erfolgreich getestet. Der Telegram-Bot-Token und die Zielkennung müssen privat verfügbar sein, um sie wieder einzurichten. Eine Sicherung dieses Materials ist bisher nicht belegt.

**Vorgeschlagene Wiederherstellung:** In der passenden TrueNAS-Version den Bereich für Alert Services/Benachrichtigungsdienste öffnen, Telegram wählen, privat gesicherte Werte eintragen, gewünschten Schweregrad festlegen und die Testfunktion auslösen. Erfolg ist der Empfang am vorgesehenen Ziel. Fehlt der private Zugang, kann die bisherige Integration nicht unverändert rekonstruiert werden; eine neue Bot-Einrichtung wäre ein neuer Vorgang.

## Wartung

1. In der WebUI Poolzustand, Kapazität, Alerts und letzte erfolgreiche Scrub-/SMART-Ergebnisse ansehen.
2. Fehlgeschlagene Aufgaben auswerten; einen SMART-Test nicht mit einem Datenbackup verwechseln.
3. Vor Konfigurationsänderungen einen **privaten** Konfigurationsexport erstellen; Secret Seed und gegebenenfalls Verschlüsselungsinformationen geschützt behandeln.
4. Updates über den für diese TrueNAS-Version vorgesehenen Updatebereich durchführen, nach Lesen der Release-Hinweise und Sicherung der Konfiguration.
5. Keine generischen `apt upgrade`-Anleitungen auf die Appliance anwenden.
6. Anschließend Pool, SMB, Scanablage, Adminzugang und Telegram-Test prüfen.

Ein existierender Plan für regelmäßige Config-Exporte, Datensnapshots, Replikation oder unabhängige Backups ist nicht belegt.

## Wiederaufbau

Die zentrale Anleitung trennt [Boot-/Konfigurationsausfall und Datenverlust](../wiederaufbau.md). Bestehende HDDs importieren, nicht neu initialisieren. Config-Backup und Datenbackup sind verschiedene Dinge. Bei der Neuerstellung von Benutzern müssen UID/GID und ACLs zu vorhandenen Daten passen; bloß gleiche Kontonamen garantieren keine identischen Rechte.

**Erfolg:** Pool online, Daten lesbar, persönlicher SMB-Test und Brother-Testscan erfolgreich, neuer Adminlogin einschließlich 2FA/SSH/sudo funktioniert und Telegram-Test kommt an.
