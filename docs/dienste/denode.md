# denode – DeNet-Node

[Zur Übersicht](../../README.md) · [Speicher](../speicher.md) · [Wartung](../betrieb.md)

## Zweck und Ist-Konfiguration

| Eigenschaft | Letzter belegter Stand |
|---|---|
| Systemname | `denode` – ausdrücklich nicht `dnode` |
| FQDN / IP | Siehe [Inventar](../inventar.md) |
| Plattform | Eigene Ubuntu Server 25.04 VM laut überliefertem Stand |
| Installation | Nach GitHub-Anleitung, als systemd-Dienst |
| Speicher | Ausschließlich QNAP über NFS; TrueNAS-Pfad entfernt |
| Externe Verbindung | TCP 55050 auf Router und VM-Ziel; Mobilfunktest erfolgreich |
| Basisschutz | UFW und unattended-upgrades bestätigt; genaue Regeln fehlen |
| SSH | Lokale Tests nach Deaktivierung von Tailscale am Windows-Testclient; endgültige Key-only-Härtung nicht separat belegt |

VM-ID, Ressourcen, Installationsverzeichnis, systemd-Unit, Programmdatei, Startargumente, Dienstkonto, NFS-Pfad und private Node-Identität sind nicht vollständig überliefert. Eine Wallet-/Node-Kennung oder ein Schlüssel wird nicht veröffentlicht.

## Versionshistorie richtig lesen

| Datum | Überlieferte Angabe | Aussage |
|---|---|---|
| 07.08.2026 | Update auf 4.1.1 angefragt | Kein vollständiger abschließender Versionsnachweis verfügbar |
| 14.08.2026 | Update auf 4.1.2 angefragt | Updatewunsch, nicht allein Installationsbeleg |
| 14.08.2026 | Anschließend 4.1.3-RC1 angefragt | RC-Ziel genannt; produktive Installation nicht abschließend belegt |
| Späterer Ausschnitt ohne genauen Versionswert | Erneut kompakte Updateanleitung gewünscht | Daraus lässt sich keine Version bestimmen |

**Zuletzt tatsächlich installierte App-Version: nicht zuverlässig dokumentiert.** Auch Ubuntu 25.04 ist nur der letzte überlieferte OS-Stand, keine aktuelle Installations- oder Supportempfehlung.

## Abhängigkeiten

Proxmox → Ubuntu-VM; QNAP → NFS-Mount → Node-Daten. Zusätzlich LAN/Gateway, gegebenenfalls DNS und die konfigurierte externe Portweiterleitung. Erst wenn der richtige NFS-Mount bereitsteht, darf die Node-Anwendung ihre Daten dort verwenden.

## Wartung und Update – vorgeschlagenes Runbook

Die exakte ursprüngliche Download-/Updateprozedur fehlt. Daher gibt es bewusst keinen geratenen `curl | bash`- oder Binary-Ersetzungsbefehl. Das heute sichtbare [DeNetPRO/Node-Projekt](https://github.com/DeNetPRO/Node) belegt nicht automatisch den damals verwendeten Installationsweg.

1. **Private Wiederherstellungsgrundlage:** tatsächliche Unit, Konfiguration, Node-Identität, Programmversion und Datenpfad sichern. Bisherige Sicherung ist nicht belegt.
2. **NFS prüfen:** [Mountprüfung](../speicher.md) durchführen. Bei fehlendem QNAP-Mount nicht mit lokalem Ersatzpfad fortfahren.
3. **Dienst identifizieren:** tatsächlich vorhandene Units ansehen. Nicht automatisch `denode.service` voraussetzen:

   ```bash
   systemctl list-units --type=service --all
   systemctl list-unit-files --type=service
   ```

4. **Unit privat lesen:** In den folgenden Befehlen `<NODE_UNIT>` durch den ermittelten vollständigen Unitnamen ersetzen. Winkelklammern nicht mitkopieren.

   ```bash
   sudo systemctl status <NODE_UNIT> --no-pager
   sudo systemctl cat <NODE_UNIT>
   sudo journalctl -u <NODE_UNIT> -n 100 --no-pager
   ```

   Unit/Logs können Credentials enthalten. Aus `ExecStart`, eingebundenen Umgebungsdateien und Arbeitsverzeichnis den echten Installationsweg ableiten, nicht ins öffentliche Repo kopieren.

5. **Zielrelease bewerten:** passende Plattform, stabile Version versus RC, Migration und Rückwärtskompatibilität anhand der zu dieser Installation gehörenden offiziellen Release-Anleitung klären.
6. **Kontrolliert stoppen:** nur wenn die geprüfte Updateanleitung das vorsieht, `sudo systemctl stop <NODE_UNIT>` ausführen. Alte Programm-/Konfigurationsfassung privat für Rückkehr aufbewahren.
7. **Update nach verifiziertem Verfahren ausführen.** Ohne passende Installationsdetails endet hier die rekonstruierbare exakte Anleitung.
8. **Starten und prüfen:** `sudo systemctl start <NODE_UNIT>`, anschließend Status, Logs und Mount prüfen. Ein bloß laufender Prozess belegt noch keinen gesunden Node.
9. **Anwendungsprüfung:** erwartete Aktivität im tatsächlich vorhandenen Node-Status prüfen; TCP 55050 lokal und von extern erreichbar. Ergebnis und Versionsausgabe ohne Identitätsdaten dokumentieren.

Bei Fehlern nicht gleichzeitig OS, Node, NFS und Firewall ändern. Zur vorherigen Programmfassung nur zurückkehren, wenn Daten-/Konfigurationsmigrationen dies erlauben. Ein VM-Snapshot ist keine zugesicherte Rückabwicklung des externen NFS-Datenbestands.

## Wiederaufbaugrenze

Eine funktional vergleichbare eigene VM, Netzwerk und QNAP-Abhängigkeit sind planbar. Derselbe Node mit identischer Identität und Datenzuordnung kann erst mit tatsächlicher Unit, Installationsquelle, privater Konfiguration und korrektem Datenpfad rekonstruiert werden. Keine zweite aktive Instanz mit derselben Node-Identität betreiben.
