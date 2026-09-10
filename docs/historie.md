# Historie und entfernte Projekte

[Zur Übersicht](../README.md) · [Aktuelles Inventar](inventar.md)

Die Historie bewahrt relevante Änderungen. Frühere Adressen und entfernte Komponenten dürfen nicht als Ist-Konfiguration übernommen werden. Datierte Anfragen sind nicht automatisch erfolgreich installierte Änderungen.

| Datum / Zeitraum | Ereignis | Heutige Einordnung |
|---|---|---|
| Vor August 2026; genaues Datum fehlt | Proxmox Mini-PC, getrennte Gäste, QNAP-NFS, AdGuard und Nginx eingerichtet | Basis des aktuellen Aufbaus, Einzelwerte teils unbekannt |
| Juli 2026 laut Erinnerungsstand | TrueNAS unter `.206` als offline erwähnt | Durch September-Neuaufbau überholt |
| 07.08.2026 | GitHub-Dokumentation gewünscht; DeNet-Update auf 4.1.1 angefragt | Dokumentationswunsch jetzt umgesetzt; App-Version dadurch nicht bewiesen |
| 14.08.2026 | DeNet-Updates 4.1.2 und später 4.1.3-RC1 angefragt | Updatehistorie, kein sicherer Endversionsstand |
| 17.08.2026 | Router-Audit abgeschlossen | Medium, DMZ/Bridged LAN Host aus, einzig TCP 55050, /23 und DHCP-Pool bestätigt |
| 17.–18.08.2026 | Eigener Mailserver zu Hause und Domain-Mailalternativen besprochen | Später zurückgestellt, nicht als aktiver Dienst dokumentiert |
| 04.09.2026 | Neue Homelab-Projekte, besonders Immich, besprochen | Planung; keine Installation bestätigt |
| 04.09.2026 | Ein Dienst pro VM/LXC ausdrücklich festgelegt | Dauerhafter Architekturstandard |
| 04.–05.09.2026 | Brother-Mailversuch und SMTP2GO-/Relay-Aufbau | Temporäres Projekt |
| 05.09.2026 | Relay-CT `105`: `.212` kollidiert mit Tailscale; Wechsel auf `.209/23` | Historischer Fehlerfall, keine aktuelle Relay-IP |
| 05.09.2026 | Windows-Tailscale beeinflusst lokale SSH-Tests | Lokale Tests zeitweise ohne Tailscale erfolgreich |
| 05.–06.09.2026 | Brother-Funktion aktualisiert; direkte Mail funktioniert | Kein eigener Relay erforderlich |
| 06.09.2026 | Relay-LXC, zugehörige DNS-Einträge und SMTP2GO-Account entfernt | Vollständig zurückgebaut |
| 07.09.2026 | TrueNAS nach Löschung alter Daten neu eingerichtet | Aktiver neuer NAS-Stand; Löschung nicht als Restoreanweisung verstehen |
| 07.09.2026 | Telegram statt E-Mail-Alerts, Pool-/Scrub-/SMART-Arbeiten bestätigt | Aktiv; exakte Pläne fehlen |
| 07.09.2026 | Brother-Scanfreigabe und Dateinamenwahl abgeschlossen | Scan-to-Netzwerkordner funktioniert |
| 08.09.2026 | TrueNAS `.209`, `admin-tsapanos`, `truenas_mt`, neues Admin-Home-Dataset, SSH und 2FA | Maßgeblicher Rollen-/Adressstand |
| 08.09.2026 | Weitere TrueNAS-Admin-/Aufräumarbeiten und Härtungsprüfung abgeschlossen | Fertig bestätigt; Einzelmaßnahme am alten Konto nicht vollständig überliefert |
| 10.09.2026 | Öffentliche, gegliederte Dokumentation aus verfügbaren Quellen erstellt | Keine Änderungen an produktiven Systemen |

## Entfernt: SMTP-Relay

- Ehemaliger LXC **CT `105`**.
- Anfangs `.212` vorgesehen, dann wegen Tailscale-Konflikt auf `.209` geändert.
- SMTP2GO und zugehörige Cloudflare-DNS-Einträge vorbereitet.
- Nach erfolgreichem direktem Brother-Mailversand vollständig zurückgebaut.
- `.209` wurde danach für TrueNAS wiederverwendet. Die ID darf nicht auf TrueNAS übertragen werden.

## Überholt: TrueNAS-Pfad für denode

Für den DeNet-Node ist ausschließlich QNAP-NFS als letzter Speicherstand überliefert. Frühere TrueNAS-Bezüge werden nicht wieder als Node-Mount eingebaut. Die genauen alten und aktuellen Pfade fehlen; es wird kein historischer Mountbefehl erfunden.

## Fortschreibung

Neue Einträge nennen Datum, tatsächlich ausgeführte Änderung und Ergebnis. Bei entfernten Komponenten aktiv genutzte Tabellen bereinigen und hier kurz den Grund festhalten. Keine Secrets, WAN-Adressen oder unbereinigten Konfigurationsausgaben hinzufügen.
