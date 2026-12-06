# Historie

[Übersicht](../README.md)

| Datum | Änderung |
|---|---|
| März/April 2026 | Erste DeNode-Installation; zeitweise zwei Storages (QNAP + TrueNAS) parallel → Fehler „duplicate partition“. Danach nur noch QNAP. |
| 03.–07.08.2026 | Proxmox, AdGuard, nginx eingerichtet; DeNode-VM neu aufgebaut (Ubuntu, systemd, kein Docker); Update auf v4.1.1 |
| 14.08.2026 | DeNode v4.1.2 / v4.1.3-RC1 |
| 17.08.2026 | Tailscale-Subnet-Router mit Route `192.168.128.0/23`; Router-Audit (nur 55050 offen) |
| Ende Aug./Anf. Sep. 2026 | SMTP-Relay-Container (CT 105) für Brother-Scan-to-Mail getestet und wieder entfernt |
| 07.–08.09.2026 | TrueNAS-VM neu aufgebaut (`.209`, RAIDZ3 aus 8 USB-/SATA-Platten), Scan-to-SMB, Telegram-Alarme, Härtung |
| 10.09.2026 | Erste Version dieser Doku |
| 12.09.2026 | TrueNAS-VM bleibt mit `io-error` stehen (USB-Platte) |
| 13.09.2026 | nginx: VHosts `adguard`, `qnap` neu; `storage` auf TrueNAS `.209` korrigiert; Wildcard-Zertifikat |
| 11.10.2026 | DeNode v4.1.3 |
| 16./17.10.2026 | **TrueNAS stillgelegt.** USB-Verbindungen zu unzuverlässig; alle 8 Platten aus den USB-Gehäusen ausgebaut. Daten wurden nicht benötigt. |
| 05.11.2026 | DeNode v4.1.4 |
| 06.12.2026 | Live-Audit aller Systeme; **Netzmaske von Host und Containern von /24 auf /23 korrigiert**; **TrueNAS-VM 100 gelöscht**; `storage`/`truenas`-Einträge aus nginx und AdGuard entfernt; Updates auf allen Systemen; Doku komplett neu |

## Warum TrueNAS weg ist

Die TrueNAS-VM bekam ihre Platten per USB-Passthrough. Bei Stromausfällen und einzelnen wackligen USB-Bridges fielen immer wieder Platten weg, und am 12.09.2026 blieb die ganze VM mit `io-error` stehen. ZFS über USB ist dafür nicht gemacht. Statt Geld in neue Hardware zu stecken, läuft der Speicher jetzt nur noch über die QNAP. Ein künftiges NAS bekommt Platten nur über echte SATA-/HBA-Anschlüsse.

## Früher vergebene Adressen

| Adresse/ID | Früher | Heute |
|---|---|---|
| `.206` | TrueNAS (bis 08.09.2026) | frei |
| `.209` | SMTP-Relay CT 105, dann TrueNAS | frei |
| `.205` | ältere QNAP-Adresse | frei |
| VM 100 | TrueNAS | gelöscht |
| CT 105 | SMTP-Relay | gelöscht |
