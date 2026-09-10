# Offene Angaben und Zukunftspläne

[Zur Übersicht](../README.md) · [Quellen und Grenzen](quellen-und-grenzen.md) · [Wiederaufbau](wiederaufbau.md)

## Fehlende Dokumentationswerte – gebündelt

Diese Punkte verlangen **keine erneute Bestätigung bereits abgeschlossener Arbeiten**. Es fehlen die konkreten Werte in den zugänglichen Quellen. Zuerst vorhandene private Exporte oder vollständige ältere Gesprächsunterlagen nutzen, wenn sie später verfügbar werden.

| Priorität für Wiederaufbau | Fehlende Angaben | Warum relevant? |
|---|---|---|
| Hoch | Existierende Backups, Ziel, letzter Lauf, Umfang und Restoretest | Ohne belegten Sicherungsbestand keine belastbare Ausfallvorsorge |
| Hoch | TrueNAS-HDD-Zuordnung, Pool/VDevs, Datasetnamen und Verschlüsselungsstatus | Daten sicher importieren statt falsche Platten initialisieren |
| Hoch | TrueNAS Config-Export, private Datenkeys falls verwendet, 2FA-/Tresor-Notfallzugang | Identität, Dienste und verschlüsselte Daten wiederherstellen |
| Hoch | QNAP-Pool/Volume, Exportpfad, NFS-Version, denode-Mountpoint und Optionen | Node vor falschem Datenpfad schützen |
| Hoch | Node-Unit, Installationsquelle, Programm-/Konfigurationspfade, Dienstkonto und privat gesicherte Identität | Bestehenden Node korrekt wiederherstellen |
| Mittel | Proxmox-/Gastversionen, VM-/CT-IDs, CPU, RAM, Bootdisks, Bridges, Storage-IDs, Autostart und Passthrough-Art | Identischer Gast-/Hostaufbau |
| Mittel | Tailscale-Gasttyp/Host/ID, OS, Forwarding und private Grants-/Routenregeln | Remotezugang reproduzieren |
| Mittel | TrueNAS-Share-/Home-Pfade, UID/GID/Gruppen und ACLs, Scannerkonto | Datenzugriff und Rollentrennung rekonstruieren |
| Mittel | Brother-Profilwerte und finales Dateinamensmuster, Mailfunktion/Versandparameter, Firmwarestand | Beide Scanabläufe identisch wiederherstellen |
| Mittel | Nginx-VHosts, Backends, Zertifikats-/Erneuerungsverfahren und Pfade | HTTPS und korrekte Weiterleitung |
| Mittel | AdGuard-Installationspfad, Upstreams, Filter, Rewrites und UI-Port | DNS-Verhalten erhalten |
| Mittel | Tatsächliche Scrub-/SMART-Pläne und Telegram-Schweregrad | Bestehende Wartungs-/Meldepolitik übernehmen |
| Ergänzend | Einzelwerte der SSH-Härtung auf anderen Systemen, Proxmox-Rollen und lokale Firewallregeln | Zielstandard und Umsetzung sauber abgrenzen |
| Ergänzend | Exakte Maßnahme am alten TrueNAS-Admin und Windows-Aufräumarbeiten | Historie präzisieren; Abschluss ist bereits bestätigt |
| Ergänzend | IPv6-/UPnP-Status, SIP/PPTP-Werte, DHCP-Absicherung des Brother | Vollständiger Router-/Adressplan |

Secrets selbst werden nicht als öffentliche Antwort oder Repository-Ergänzung benötigt. Es genügt öffentlich zu dokumentieren, **dass** sie privat gesichert sind und welcher Wiederherstellungsbestand erforderlich ist.

## Aufgelöste scheinbare Widersprüche

| Ältere Aussage | Maßgeblicher neuer Stand |
|---|---|
| TrueNAS offline bzw. `.206` | Neu eingerichtet; seit 08.09. `.209`, gehärtet und geprüft |
| `.209` ist SMTP-Relay | Relay entfernt, IP jetzt TrueNAS |
| `.212` für Relay vorgesehen | Konflikt; `.212` gehört Tailscale |
| TrueNAS als DeNet-Speicher | DeNet nutzt nur QNAP-NFS |
| Mailversand braucht lokalen Relay | Brother sendet nach Feature-Update direkt |
| Einen bestehenden Ubuntu-Server für neue Dienste mitnutzen | Ausdrücklich ausgeschlossen: eigene VM/LXC pro unabhängigem Dienst |

Es gibt keinen wesentlichen ungelösten Adresswiderspruch. Offen ist, ob alle abhängigen DNS-/Proxyziele nach dem TrueNAS-IP-Wechsel ebenfalls angepasst wurden; ihre Werte sind nicht überliefert. Das ist kein Nachweis einer aktuell fehlerhaften Konfiguration.

## Tatsächlich besprochene Zukunftspläne

| Vorhaben | Status und Rahmen |
|---|---|
| Immich für Handy-Fotos auf NAS | Gewünscht; keine Einrichtung bestätigt. Eigene VM/LXC, nicht auf denode ergänzen. Speicherziel und Ressourcen noch offen |
| Eigener Mailserver / Domain-Mailadressen | Zurückgestellt; kein aktiver Dienst daraus ableiten |
| Eigene SSH-Keys und weitere Härtung für denode, AdGuard und Proxmox | Besprochen; separate Abschlussbelege fehlen |
| Homelab-Dokumentation auf GitHub | Mit dieser Dokumentation umgesetzt; weitere Werte können später ergänzt werden |

## Neu vorgeschlagene nächste Schritte

1. Vorhandenen privaten Sicherungsbestand dokumentieren und fehlende Sicherungswege festlegen.
2. Für Wiederaufbau entscheidende Speicher-/Node-Werte aus privaten Konfigurationen ergänzen.
3. Einen isolierten Restoretest planen, dessen Ergebnis später als echter Beleg festgehalten wird.
4. Bei der nächsten ohnehin anstehenden Wartung fehlende Versions-/Ressourcenwerte mitführen.

Diese Reihenfolge ist eine neue Empfehlung aus den Dokumentationslücken, kein früher beschlossenes Projektprogramm. Es wurden dafür keine Homelab-Systeme verändert.
