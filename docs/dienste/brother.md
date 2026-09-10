# Brother MFC-L5750DW und Scanabläufe

[Zur Übersicht](../../README.md) · [TrueNAS](truenas.md) · [Fehlerbehebung](../fehlerbehebung.md)

## Gerät und bestätigte Nutzung

Brother MFC-L5750DW, Monolaser-Multifunktionsgerät im LAN mit statischer IP gemäß [Inventar](../inventar.md). Adminpasswort wurde gesetzt und später geändert; es wird nicht veröffentlicht. Die aktuelle Firmwareversion ist nicht dokumentiert.

| Funktion | Stand |
|---|---|
| Netzwerkanschluss und feste IP | Bestätigt |
| Scan-to-Mail direkt am Gerät | Funktioniert nach Brother-Tool-/Firmware-/Feature-Aktualisierung, 05.–06.09.2026 |
| Scan-to-Netzwerkordner | Erfolgreich eingerichtet, 07.09.2026 |
| Duplexdruck/-scan, FTP/SFTP und weitere Möglichkeiten | In Gesprächen abgefragt; konkrete aktivierte Profile und Moduswerte nicht vollständig überliefert |
| Eigener SMTP-Relay | Nicht erforderlich; entfernt |

Es werden keine zusätzlichen Funktionszusagen aus einem Modellnamen abgeleitet. Für Massenscans wurde der Netzwerkordner bevorzugt.

## Scan-to-Mail

Anfangs führte die gewählte Funktion zu einem Hinweis auf einen nicht verbundenen PC. Ein direkter Outlook-/Hotmail-SMTP-Versuch mit App-Kennwort scheiterte. Daraufhin wurde ein SMTP2GO-/Relay-Aufbau begonnen.

Nach Aktualisierung/Freischaltung der Brother-Funktion konnte das Gerät direkt E-Mails senden; Empfang wurde bestätigt. Der erfolgreiche Ablauf erforderte keinen eigenen SMTP-Relay. Welcher konkrete Versanddienst und welche SMTP-/TLS-Parameter am Ende benutzt wurden, ist nicht zuverlässig überliefert. Aus dem beobachteten Brother-Absender wird kein Anbieter oder Protokoll abgeleitet.

**Praktischer Ablauf:** Am Gerät die eingerichtete direkte Mailfunktion wählen, vorgesehenes Ziel verwenden, Testseite scannen und Eingang einschließlich Anhang prüfen. Die genauen Menübezeichnungen hängen vom installierten Feature ab. Die PC-Scan-Funktion ist nicht derselbe Ablauf.

## Scan-to-Netzwerkordner

Bestätigt ist die funktionierende TrueNAS-Scanablage. Der genaue UNC-Pfad und das Scannerkonto fehlen. Das Schema für einen späteren Wiederaufbau lautet:

```text
\\192.168.129.209\<SMB_FREIGABE>\<OPTIONALER_UNTERORDNER>
```

Dies ist ausdrücklich ein **Platzhalter**, kein vorhandener Freigabename. Die IP ist aktuell; Namen und Authentifizierung müssen aus einer privaten Sicherung oder den ursprünglichen Profildetails kommen.

### Dateibenennung

Am 07.09. wurden „File Name Style“-Varianten mit Name, Date und Counter besprochen. Die Datumsvarianten machten den Namen durch enthaltene Uhrzeit länger; auch der Counter störte. Am Ende wurde entschieden, beim Namen zu bleiben, und die Funktion bestätigt. Als gewählter Basisname wurde **`Scan`** genannt. Das exakte finale Style-Feld und resultierende Dateinamensmuster sind nicht eindeutig überliefert. Es wird deshalb nicht behauptet, ein Counter sei technisch komplett deaktiviert.

### Vorgeschlagene Wiederherstellung des Profils

1. TrueNAS-Pool, SMB-Freigabe und vorgesehenen Benutzer zuerst wiederherstellen.
2. Den bekannten Zielpfad von einem Windows-PC mit der passenden Rolle testen. Keine Adminzugangsdaten als bequemen Ersatz verwenden.
3. In der Brother-Webverwaltung das Netzwerk-Scanprofil öffnen oder neu anlegen.
4. Tatsächlichen UNC-Pfad, privaten Benutzernamen und das zugehörige Passwort eintragen. Kein geratenes Konto verwenden.
5. Basisnamen `Scan` setzen; gewünschtes Dateinamensmuster anhand einer Probe wählen. Historische DPI-, PDF-, Farb- und Duplexwerte fehlen.
6. Am Gerät das Profil auswählen, eine Testseite scannen und die Datei am Ziel öffnen.
7. Zweiten Testscan auslösen, um zu prüfen, dass Dateinamen nicht unbeabsichtigt überschrieben werden.

**Erfolg:** Datei landet ohne PC-Scan-Anwendung im vorgesehenen NAS-Ordner, ist vollständig lesbar und die persönliche SMB-Rolle kann sie wie vorgesehen verwenden.

## Was privat gesichert werden sollte

Gerätekonfiguration beziehungsweise Scanprofilwerte, Firmware-/Featurestand, Zielpfad, Kontozuordnung und Mailprofil. Ob ein Export bereits existiert, ist unbekannt. Keine Adressbücher oder private Empfängerlisten ins Repository übernehmen.

## Nicht wieder aufbauen

Der frühere SMTP-Relay-LXC CT `105`, sein SMTP2GO-Account und die zugehörigen DNS-Einträge wurden entfernt. Der aktuelle Scanbetrieb ist kein Grund, sie erneut anzulegen. Die frühere Relay-Adresse gehört jetzt TrueNAS.
