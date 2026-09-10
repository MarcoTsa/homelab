# Zugänge und Standard für neue Instanzen

[Zur Übersicht](../README.md) · [TrueNAS](dienste/truenas.md) · [Notfall](wiederaufbau.md)

## Rollen und Schlüssel

Der technische Administrationsname lautet **`admin-tsapanos`**, nicht `admin`. SSH-Schlüssel werden in **Bitwarden** erzeugt und dort verwaltet. Auf das Ziel kommt ausschließlich der Public Key. Diese Dokumentation enthält bewusst auch keine echten öffentlichen Schlüssel, weil sie für das Verständnis nicht nötig sind.

Auf TrueNAS ist `admin-tsapanos` Full Admin mit WebUI-2FA, Ed25519-Key-Zugang und sudo; der Account wird nicht für SMB verwendet. Der persönliche SMB-Nutzer heißt **`truenas_mt`** und hat keinen Admin-/SSH-Zweck. Die genaue Scanneridentität ist nicht überliefert und darf nicht mit einem der beiden Accounts gleichgesetzt werden.

## Umsetzungsmatrix

H01 und H09 sind die Quellen für den belegten Stand. „Nicht einzeln belegt“ ist kein Hinweis, die abgeschlossene Härtung erneut durchzuführen.

| Merkmal | Nginx-LXC | denode-VM | AdGuard-LXC | Proxmox-Host | TrueNAS-VM |
|---|---|---|---|---|---|
| Eigene Instanz für Dienst | Bestätigt | Bestätigt | Bestätigt | Host | Bestätigt |
| `admin-tsapanos` | Im Zugangsstand belegt | Zielstandard; lokale Umsetzung nicht separat belegt | Zielstandard; lokal nicht separat belegt | Zielstandard; lokal nicht separat belegt | Bestätigt |
| SSH-Key aus Bitwarden | Key-Login mit Passphrase bestätigt | Eigener Key geplant; Umsetzung nicht abschließend belegt | Eigener Key geplant; Umsetzung nicht abschließend belegt | Eigener Key geplant; Umsetzung nicht abschließend belegt | Ed25519-Key bestätigt |
| Root-SSH aus | Bestätigt | Nicht abschließend belegt | Nicht abschließend belegt | Nicht abschließend belegt | Härtung insgesamt bestätigt; Einzelschalter nicht vollständig überliefert |
| Passwort-SSH aus | Zielstandard; expliziter Einzelbeleg fehlt | Zielstandard | Zielstandard | Zielstandard | Abschluss bestätigt; effektive Einzelwerte fehlen |
| sudo | Standard vorgesehen; Detail fehlt | Nicht separat belegt | Nicht separat belegt | Nicht separat belegt | Bestätigt |
| WebUI-2FA | Nicht dokumentiert | Keine belegte WebUI-Konfiguration | Nicht dokumentiert | Nicht dokumentiert | Bestätigt |
| Host-Firewall | UFW 22/80/443 bestätigt | UFW bestätigt; Regelliste fehlt | Nicht dokumentiert | Nicht dokumentiert | Nicht dokumentiert |
| Automatische Updates | Nicht dokumentiert | unattended-upgrades bestätigt | Nicht dokumentiert | Nicht dokumentiert | Kein Linux-Paketmanager-Standard anzuwenden |

Der Tailscale-Router hat keine separat überlieferten Härtungsdetails. Die deaktivierte UFW aus der SMTP-Fehlersuche betraf den inzwischen entfernten Relay-Container; sie gilt nicht für TrueNAS oder alle LXC.

## Zielstandard für neue Linux-VMs und LXC

**Vorgeschlagener Ablauf.** Gilt für eine neue, gewöhnliche Linux-Instanz. TrueNAS wird über die eigene Verwaltung konfiguriert. Proxmox erfordert ein gesondertes Rollen-/Clusterkonzept; dort nicht pauschal Gruppen, SSH-Zugänge oder Firewallregeln ersetzen.

1. **Instanz planen:** eigener Dienst, freier Name und freie IP außerhalb des DHCP-Pools. ID, Distribution, Version, CPU, RAM, Bootdisk und Storage tatsächlich festlegen und dokumentieren.
2. **Basissystem installieren:** unterstützte Version für den Dienst wählen. Gateway, /23-Maske, DNS und Zeitsynchronisierung konfigurieren. Eine alte Ubuntu-Versionsangabe ist kein Installationsziel.
3. **Konsole sichern:** funktionierenden Proxmox-Konsolenzugang behalten, bevor SSH eingeschränkt wird.
4. **Admin einrichten:** auf Debian/Ubuntu beispielsweise `sudo adduser admin-tsapanos` und `sudo usermod -aG sudo admin-tsapanos`, sofern der Nutzer noch nicht existiert. Andere Distributionen können abweichende sudo-Gruppen verwenden.
5. **Schlüssel:** pro System einen Schlüssel in Bitwarden erzeugen/zuordnen; Public Key für `admin-tsapanos` hinterlegen. Keine lokale `ssh-keygen`-Erzeugung als abweichenden Standard einführen.
6. **Zweiten Login testen:** mit dem neuen Account anmelden und `sudo -v` ausführen. Den bisherigen Zugang noch offen lassen.
7. **SSH härten:** erst jetzt Root-Login und Passwortmethoden sperren; effektive Konfiguration prüfen. Bei bestehenden MFA-Anforderungen nicht unbedacht Keyboard-Interactive abschalten.
8. **Firewall:** Managementzugang zuerst erlauben, dann ausschließlich benötigte Dienstports. DHCP/DNS/NFS/Forwarding entsprechend Rolle berücksichtigen; kein universelles Regelset auf Router oder NAS anwenden.
9. **Updates und Sicherung:** Paketquellen, Updateweg, Wartungsfenster, Sicherungsziel und Wiederherstellung festlegen.
10. **Abschluss:** IP, Domain, Rolle, tatsächliche Ressourcen, Zugriff und Sicherungsstand in dieser Dokumentation ergänzen.

### Public Key auf einem neuen Debian-/Ubuntu-Gast hinterlegen

Als `admin-tsapanos` mit bereits vorhandenem Konsolen-/temporärem Zugang:

```bash
install -d -m 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
nano ~/.ssh/authorized_keys
```

In der Datei den Public Key aus Bitwarden als eigene Zeile ergänzen; vorhandene Schlüssel nicht unbeabsichtigt überschreiben. Die Dateien müssen diesem Nutzer gehören. Home-Pfad und Shell auf dem tatsächlichen System verwenden; TrueNAS-Home-Datasets werden nicht mit dieser generischen Anleitung ersetzt.

### SSH-Einstellungen und Prüfungen

Gewünschte Direktiven für den einfachen Key-only-Standard ohne SSH-MFA:

```text
PubkeyAuthentication yes
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
```

Dies ist **keine Kopie einer vorhandenen Konfigurationsdatei**. Übliche Linux-Konfiguration: `/etc/ssh/sshd_config`, gegebenenfalls eingebundene Dateien in `/etc/ssh/sshd_config.d/`. Include- und Match-Regeln können das Ergebnis beeinflussen; keine angeblich überall wirksame Drop-in-Datei voraussetzen.

```bash
sudo /usr/sbin/sshd -t
sudo /usr/sbin/sshd -T
```

`-t` muss ohne Fehler enden. `-T` zeigt effektive globale Einstellungen; bei Match-Regeln zusätzlich mit passenden Verbindungsparametern prüfen. Anschließend nur die tatsächlich vorhandene SSH-Unit neu laden, auf Debian/Ubuntu üblicherweise:

```bash
sudo systemctl reload ssh
```

**Aussperrungsrisiko:** Erst eine neue, zweite SSH-Verbindung mit Key und funktionierendem sudo testen; dann die alte Sitzung schließen. Ein fehlgeschlagener neuer Login wird über die offene Sitzung oder Proxmox-Konsole repariert. Kein Neustart des ganzen Hosts als erster Reparaturversuch.

## Geheimnisverwaltung

| Material | Öffentliche Dokumentation | Privater Umgang |
|---|---|---|
| SSH Private Keys | Nur Rolle und Verwaltungskonzept | Bitwarden ist bestätigt |
| Passwörter, sudo-/SMB-Zugang | Nur Kontonamen und Rechte | Kein bestätigter vollständiger Ablageplan |
| TrueNAS-2FA und Recovery | Aktivierung erwähnen | Sichere Wiederherstellungsmöglichkeit nötig; vorhandene Ablage nicht belegt |
| Telegram-Bot-Token und Empfängerkennung | Nicht aufnehmen | Für Alert-Wiederherstellung nötig; Ablage unbekannt |
| Cloudflare-/ACME-/Tailscale-Zugang | Nur Funktion beschreiben | Privat sichern; exakte verwendete Credentials nicht dokumentiert |

Eine öffentliche Dokumentation ersetzt weder einen Passworttresor noch einen offline erreichbaren Notfallzugang.
