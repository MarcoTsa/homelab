# AdGuard Home, Nginx und Tailscale

[Zur Übersicht](../../README.md) · [Netzwerk](../netzwerk.md) · [Inventar](../inventar.md)

## AdGuard Home

### Zweck und bestätigter Betrieb

Eigener LXC für DNS-Filterung. Die Proximus Internet Box verwendet AdGuard als DNSv4-Server; das wurde als funktionierend bestätigt (H01/H02). IP siehe Inventar. Distribution, AdGuard-Version, CT-ID, WebUI-Port, Upstreams, Filterlisten, Rewrites und Clientspezifika sind nicht dokumentiert.

### Konfiguration und Wartung

`AdGuardHome.yaml` und das zugehörige Datenverzeichnis sind relevante Sicherungsbestandteile laut AdGuard-Dokumentation. Der tatsächliche Installationspfad ist unbekannt; `/opt/AdGuardHome` wird deshalb nicht als Ist-Pfad eingetragen. YAML kann sensible Angaben enthalten und bleibt privat.

**Vorgeschlagener Ablauf:**

1. Mit der tatsächlichen Administrationsmethode am LXC anmelden; WebUI-/SSH-Zugang ist nicht im Detail überliefert.
2. Version und Installationsart feststellen, Release-Hinweise des passenden Updatewegs lesen.
3. Konfiguration und Daten konsistent privat sichern. Bei manueller Bearbeitung der YAML den Dienst stoppen, da laufendes AdGuard Änderungen überschreiben kann.
4. Das zum Installationsverfahren passende Update durchführen; kein blindes Neuinstallieren über ein beliebiges Skript.
5. DNS-Auflösung direkt gegen AdGuard testen und anschließend normale Clientauflösung sowie Filterfunktion prüfen.

### Wiederherstellung

Aus LXC-Backup wiederherstellen oder eine eigene neue Instanz aufsetzen. IP und Router-DNS-Zuordnung gemäß Inventar setzen. Falls vorhanden, passende private Konfiguration und Daten mit korrekten Rechten wieder einspielen. Ohne Sicherung sind Upstreams, Listen und Rewrites neu festzulegen – keine identische Wiederherstellung.

**DNS-Ausfall:** Für lokale Rettungsarbeiten die bekannten IPs verwenden. Eine vorübergehend alternative DNS-Konfiguration wäre eine bewusste Notfalländerung; sie ist nicht als aktueller sekundärer DNS-Server dokumentiert.

## Nginx

### Zweck und bestätigter Betrieb

Eigener LXC, manuell verwalteter Reverse Proxy **ohne Nginx Proxy Manager**. HTTPS funktioniert. UFW-Regeln für 22/80/443, SSH-Key mit Passphrase und deaktivierter Root-SSH-Login sind bestätigt (H01). VHostliste, Backends, TLS-Verfahren und Zertifikatserneuerung fehlen.

### Konfigurationsorte und Diagnose

`/etc/nginx/nginx.conf` ist ein üblicher Linux-Paketpfad, kein bestätigter lokaler Dateipfad. `sites-available`/`sites-enabled` dürfen ebenso wenig ungeprüft vorausgesetzt werden. Die aktive Konfiguration kann auf dem Nginx-System ermittelt werden:

```bash
sudo nginx -t
sudo nginx -T
```

`-t` prüft die Konfiguration, `-T` gibt zusätzlich die eingebundenen Dateien aus. **Die Ausgabe von `-T` privat behandeln:** eingebettete Header oder Upstream-Zugangsdaten könnten enthalten sein.

### Wartung und Wiederherstellung

1. Aktive Nginx-Konfiguration und TLS-Material privat sichern. Eine vorhandene automatische Sicherung ist nicht belegt.
2. Vor Konfigurationswechsel `sudo nginx -t` ausführen und Fehler korrigieren.
3. Erst bei erfolgreichem Test neu laden:

   ```bash
   sudo nginx -s reload
   ```

4. Jeden tatsächlich konfigurierten Hostnamen im Browser testen: richtiger Dienst, gültiger Name/Zertifikat, erfolgreiche Anmeldung.
5. Bei Restore Backend-IP, Backend-Port, Zertifikatspfade und Namensauflösung aus der Sicherung übernehmen. Keine ungeprüfte alte `.206`-Zuordnung für TrueNAS weiterverwenden.
6. Fehlen TLS-Schlüssel/Zertifikate, über ein passendes neu festgelegtes Verfahren ersetzen. ACME-DNS-01 und Cloudflare-Token sind keine bestätigten bisherigen Einstellungen.

Eine öffentliche Portweiterleitung auf 80/443 wird durch diese Schritte nicht benötigt oder als vorhanden angenommen. Ob das bisherige Zertifikatsverfahren ohne solche Ports funktioniert, muss aus seiner tatsächlichen Konfiguration hervorgehen.

## Tailscale Subnet Router

### Zweck und bestätigter Betrieb

Dedizierte Routerfunktion zum LAN `192.168.128.0/23`, feste Adresse laut Inventar (H01/H05). Kein belegter Exit Node. Gasttyp, Distribution, Instanz-ID, Forwarding-Konfiguration und Tailnet-Zugriffsregeln fehlen.

### Vorgeschlagene Diagnose

Auf einer vorhandenen Linux-Tailscale-Installation:

```bash
tailscale status
tailscale ip -4
sysctl net.ipv4.ip_forward
```

Die Tailscale-Ausgaben bleiben privat; sie können weitere Geräteidentitäten enthalten. Für IPv4-Weiterleitung wird ein aktives Forwarding erwartet. Mit einem entfernten Client zusätzlich ein konkretes LAN-Ziel und dessen Dienstport testen. „Tailscale verbunden“ allein beweist noch keinen funktionierenden Subnetzzugriff.

### Vorgeschlagener Neuaufbau

1. Eigene passende Instanz mit der bekannten freien Zieladresse erstellen; alte Instanz nicht parallel mit derselben IP starten.
2. Tailscale gemäß offizieller Anleitung für dieses Betriebssystem installieren und privat authentifizieren.
3. IP-Forwarding entsprechend der Plattform dauerhaft aktivieren.
4. Auf dem dafür vorgesehenen Subnet Router die LAN-Route bekanntgeben:

   ```bash
   sudo tailscale set --advertise-routes=192.168.128.0/23
   ```

5. Route in der Tailscale-Verwaltung freigeben und Zugriff durch Grants/ACLs sowie Client-Routenannahme passend konfigurieren.
6. Aus einem fremden Netz auf ein bekanntes LAN-Ziel zugreifen. Danach getrennt prüfen, ob lokale Zugriffe ohne Tailscale ebenfalls funktionieren.

Diese Schritte folgen dem Herstellerprinzip; NAT-Verhalten, bestehende Grants und frühere Plattformdetails wurden nicht rekonstruiert. Ohne privaten Tailnet-Zugang ist der Remote-Zugang nicht wiederherstellbar. Der lokale Proxmox-Zugang bleibt der Rettungsweg.
