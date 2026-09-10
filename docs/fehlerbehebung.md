# Fehlerbehebung und gelöste Probleme

[Zur Übersicht](../README.md) · [Inventar](inventar.md) · [Notfall](wiederaufbau.md)

## Schnelle Einordnung

| Symptom | Zuerst prüfen | Nächste Anlaufstelle |
|---|---|---|
| Alle Gäste weg | Host, Strom, LAN, Proxmox direkt per IP | [Proxmox](dienste/proxmox.md) |
| IP funktioniert, Hostname nicht | DNS-Antwort und Clientresolver | [Netzwerk](netzwerk.md) |
| SSH timeout/refused | Richtige IP, Route, Listener, Firewall | Ablauf unten |
| HTTPS liefert falschen Dienst oder Gatewayfehler | VHost und Backendziel, besonders TrueNAS-IP | [Nginx](dienste/netzwerkdienste.md) |
| SMB-Anmeldung klappt, Schreiben nicht | Share- und Dataset-ACL, richtige Identität | [Speicher](speicher.md) |
| Node startet nicht oder schreibt lokal | QNAP/NFS-Mount vor Anwendung prüfen | [denode](dienste/denode.md) |
| Brother erwartet PC | Direkte Gerätefunktion versus PC-Scan | [Brother](dienste/brother.md) |
| Telegram bleibt aus | Alertdienst, Netzwerk, privates Token/Ziel, Testfunktion | [TrueNAS](dienste/truenas.md) |

## Dokumentierte Fälle

### 1. SSH zum damaligen SMTP-Relay nicht erreichbar – 04.–05.09.2026

**Symptome:** Windows `Test-NetConnection` zu TCP 22 scheiterte mit Refused/Timeout. Im LXC zeigte `ss` einen Listener auf `0.0.0.0:22`. UFW war testweise deaktiviert; im dortigen `tcpdump` kamen keine passenden Pakete an.

**Belegte Ursache:** Der neue Relay sollte zunächst `.212` verwenden. Diese IP gehörte bereits dem Tailscale-Subnet-Router. Zusätzlich beeinflusste Tailscale auf dem Windows-PC lokale Tests; alte Instanzen/MAC-/ARP-Zuordnungen sorgten für Verwirrung. Nicht jeder fehlgeschlagene Test lässt sich rückblickend einer einzelnen Paketursache zuordnen.

**Lösung:** Relay auf `.209/23` geändert, lokale Verbindung erfolgreich getestet und Tailscale für den lokalen Test deaktiviert. Der Relay wurde anschließend vollständig entfernt. **Heute ist `.209` TrueNAS, nicht Relay.**

**Lerneffekt:** Bei Listener ohne ankommende Pakete zuerst Zieladresse, IP-Konflikt, ARP und Route prüfen. Deaktivierte Firewall allein beweist keine erreichbare Netzwerkstrecke. Eine damalige Testabschaltung nicht als dauerhafte Firewallkonfiguration übernehmen.

### 2. Brother: PC-Hinweis statt direktem Mailversand – 04.–06.09.2026

**Symptom:** Gewählte Scan-to-Mail-Funktion meldete einen nicht verbundenen PC; ein Outlook-/Hotmail-SMTP-Versuch schlug ebenfalls fehl.

**Lösung:** Brother-Tool-/Firmware-/Feature-Aktualisierung für direkten Versand; anschließend erfolgreiche direkte E-Mail vom Gerät. Der SMTP2GO-/Relay-Umweg wurde zurückgebaut. Die genaue Ursache des Outlook-SMTP-Fehlers ist nicht dokumentiert; nicht pauschal auf Passwort, Port oder TLS festlegen.

### 3. TrueNAS Admin-Home/SSH – 08.09.2026

**Belegtes Ergebnis:** Ein neues Dataset wurde erstellt und dem Nutzer zugeordnet; danach wurden Home-/SSH-Funktion und die abschließende Härtung als erfolgreich bestätigt.

**Grenze:** Ursprüngliche Fehlermeldung, Datasetname und genaue Ursache fehlen. Deshalb wird keine erfundene ACL- oder Shell-Ursache behauptet. Bei einem ähnlichen Fehler Home-Zuordnung, Eigentümer, Rechte, hinterlegten Public Key und erlaubte Rolle gezielt prüfen.

### 4. Brother-Dateinamen zu lang – 07.09.2026

**Symptom:** Date-Varianten enthielten zusätzlich Uhrzeit; Counter störte trotz Rücksetzen.

**Entscheidung:** Beim Namen bleiben; funktionierender Scan bestätigt. Eine technische Entfernung sämtlicher Counter ist nicht belegt. [Details zur Benennung](dienste/brother.md).

## Vorgeschlagene SSH-Diagnose ohne pauschale Abschaltungen

### Auf dem Windows-Client

```powershell
Test-NetConnection 192.168.129.209 -Port 22
route print
Get-NetNeighbor -IPAddress 192.168.129.209
```

Prüfen, ob das Ziel lokal oder unerwartet über eine VPN-Route läuft. Bei Vergleichstests Tailscale nur auf dem lokalen Testclient vorübergehend deaktivieren; **nicht die einzige aktive Remoteverbindung trennen**. Keine dauerhafte Deaktivierung als Standard übernehmen.

### Auf der Zielkonsole eines passenden Linux-Gasts

```bash
ip -br address
ip route
sudo ss -lntp
sudo ufw status verbose
```

UFW nur prüfen, wenn auf diesem System tatsächlich vorhanden. Für TrueNAS die eigene Dienstverwaltung verwenden.

Bei installiertem tcpdump und bekanntem privaten Clientziel kann man gezielt beobachten:

```bash
sudo tcpdump -ni any 'tcp port 22 and host <CLIENT_LAN_IP>'
```

Platzhalter ersetzen. Mitschnitt auf den konkreten Test begrenzen; Rohdaten nicht veröffentlichen.

| Beobachtung | Einordnung |
|---|---|
| Keine Pakete auf dem Ziel | Route, falsche IP, Konflikt oder vorgelagerte Filter untersuchen |
| Pakete erreichen Ziel, kein Listener | SSH-Dienst/Bindadresse prüfen |
| Verbindung steht, Anmeldung scheitert | Kontoname, Schlüsselbereitstellung, Berechtigungen und SSH-Regeln prüfen |
| Hostkeywarnung nach Neuinstallation | Zielidentität an Konsole prüfen; gespeicherten Key erst danach gezielt ersetzen |

„Refused“ deutet oft auf aktive Ablehnung oder fehlenden Listener hin, „Timeout“ auf ausbleibende Antwort. Beides allein beweist keine konkrete Firewallursache.

## SMB- und Node-Diagnose

**SMB:** TCP-Verbindung prüfen, dann richtigen Account und UNC-Pfad. Alte Windows-Anmeldedaten können eine andere Rolle verwenden; nur gezielt die betreffende Verbindung/Anmeldeinformation korrigieren. Dass frühere Windows-Aufräumarbeiten abgeschlossen wurden, belegt nicht deren genaue Schritte.

**Node:** Erst QNAP erreichbar und NFS wirklich gemountet? Danach Dienststatus und Logs. Bei fehlendem Mount den Node nicht wiederholt starten, bis er auf eine falsche lokale Datenablage ausweicht.
