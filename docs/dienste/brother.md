# Brother-Drucker/Scanner

[Übersicht](../../README.md)

| Eigenschaft | Wert |
|---|---|
| Modell | Brother MFC-L5750DW (unter Linux teils als MFC-L5775DW angezeigt – am Gerät prüfen) |
| IP | `192.168.129.100` (statisch am Gerät, liegt im DHCP-Pool) |

## Funktionen

| Funktion | Stand |
|---|---|
| Drucken (Linux/Windows) | funktioniert; unter CachyOS gab es doppelte Queues und eine gedrehte Duplex-Rückseite (Einstellung lange/kurze Kante) |
| Scan-to-SMB | lief bis Oktober 2026 auf eine TrueNAS-Freigabe – **seit TrueNAS-Abschaltung ohne Ziel** |
| Scan-to-E-Mail | Stand offen |

Empfehlung für Linux: eine einzige IPP-Queue `ipp://192.168.129.100/ipp/print` (oder `socket://192.168.129.100:9100` mit Brother-Treiber) statt automatisch erkannter Duplikate.

Neues Scan-Ziel (z. B. QNAP-Freigabe) siehe [Offene Punkte](../offene-punkte.md).
